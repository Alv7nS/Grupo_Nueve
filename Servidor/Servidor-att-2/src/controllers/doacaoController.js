const doacaoModel = require('../models/doacaoModel');
const pontoRecolhaModel = require('../models/pontoRecolhaModel');

const MENSAGENS_POR_DEFEITO = {
  em_avaliacao: 'A equipa está a analisar as fotografias.',
  aprovada: 'Consulte as instruções de entrega.',
  recusada: 'Tecido sem condições de aproveitamento.',
  entregue: 'Doação recebida. Obrigado!',
};

const PONTOS_POR_ENTREGA = 120; // igual ao valor da stored procedure

function textoOuNull(valor) {
  const t = typeof valor === 'string' ? valor.trim() : '';
  return t || null;
}

function idValido(valor) {
  const id = Number(valor);
  return Number.isInteger(id) && id > 0 ? id : null;
}

// GET /doacoes
//  - doador: as suas doações
//  - gestor: todas, ou filtradas com ?estado=em_avaliacao
async function listar(req, res) {
  if (req.utilizador.tipo === 'gestor') {
    const estado = req.query.estado;
    if (estado && !doacaoModel.ESTADOS.includes(estado)) {
      return res.status(400).json({ erro: `Estado inválido. Use: ${doacaoModel.ESTADOS.join(', ')}.` });
    }
    return res.json({ doacoes: await doacaoModel.listarTodas(estado) });
  }
  res.json({ doacoes: await doacaoModel.listarPorUtilizador(req.utilizador.id) });
}

// GET /doacoes/:id — só o dono ou um gestor
async function obterUma(req, res) {
  const id = idValido(req.params.id);
  const doacao = id && (await doacaoModel.obter(id));
  if (!doacao || (req.utilizador.tipo !== 'gestor' && doacao.utilizador_id !== req.utilizador.id)) {
    return res.status(404).json({ erro: 'Doação não encontrada.' });
  }
  res.json({ doacao });
}

// POST /doacoes/fotografias (multipart, campo "fotos", até 4 imagens)
async function enviarFotografias(req, res) {
  const ficheiros = req.files || [];
  if (!ficheiros.length) {
    return res.status(400).json({ erro: 'Envie pelo menos uma fotografia (campo "fotos").' });
  }
  res.status(201).json({ fotografias: ficheiros.map((f) => `/uploads/${f.filename}`) });
}

// POST /doacoes — o doador é sempre quem tem sessão iniciada
async function submeter(req, res) {
  const b = req.body || {};
  const categoria = textoOuNull(b.categoria);
  const estadoPeca = textoOuNull(b.estado_peca);
  const tecido = textoOuNull(b.tecido);

  if (!categoria || !estadoPeca || !tecido) {
    return res.status(400).json({
      erro: 'Dados inválidos. Indique categoria, estado da peça e tecido.',
    });
  }

  // só aceita fotografias enviadas para o servidor ou imagens da app
  const fotografias = Array.isArray(b.fotografias)
    ? b.fotografias.filter(
        (f) => typeof f === 'string' && (f.startsWith('/uploads/') || f.startsWith('assets/'))
      )
    : [];
  if (!fotografias.length) {
    return res.status(400).json({ erro: 'A doação precisa de pelo menos uma fotografia.' });
  }

  let id;
  try {
    id = await doacaoModel.criar({
      utilizador_id: req.utilizador.id,
      categoria,
      estado_peca: estadoPeca,
      tecido,
      composicao: textoOuNull(b.composicao),
      observacoes: textoOuNull(b.observacoes),
      fotografias,
    });
  } catch (err) {
    if (err.code === 'ER_NO_REFERENCED_ROW_2') {
      return res.status(400).json({ erro: 'Utilizador inexistente.' });
    }
    throw err;
  }

  res.status(201).json({ doacao: await doacaoModel.obter(id) });
}

// PATCH /doacoes/:id/estado — só gestores (aprovar, recusar, marcar entregue)
async function alterarEstado(req, res) {
  const id = idValido(req.params.id);
  const estado = (req.body || {}).estado;

  if (!id) return res.status(400).json({ erro: 'Identificador inválido.' });
  if (!doacaoModel.ESTADOS.includes(estado)) {
    return res.status(400).json({
      erro: `Estado inválido. Use: ${doacaoModel.ESTADOS.join(', ')}.`,
    });
  }

  const atual = await doacaoModel.obter(id);
  if (!atual) return res.status(404).json({ erro: 'Doação não encontrada.' });
  if (atual.estado === 'entregue') {
    return res.status(409).json({ erro: 'Esta doação já foi entregue e não pode mudar de estado.' });
  }

  const mensagem = textoOuNull((req.body || {}).mensagem_estado) || MENSAGENS_POR_DEFEITO[estado];

  try {
    await doacaoModel.alterarEstado(id, estado, mensagem);
  } catch (err) {
    if (err.sqlState === '45002') return res.status(404).json({ erro: 'Doação não encontrada.' });
    if (err.sqlState === '45001') return res.status(400).json({ erro: 'Estado inválido.' });
    throw err;
  }

  res.json({ doacao: await doacaoModel.obter(id) });
}

// PATCH /doacoes/:id/ponto-recolha { ponto_recolha_id } — o doador escolhe
// onde vai entregar (só nas suas doações aprovadas)
async function escolherPontoRecolha(req, res) {
  const id = idValido(req.params.id);
  const pontoId = idValido((req.body || {}).ponto_recolha_id);
  if (!id || !pontoId) return res.status(400).json({ erro: 'Indique um ponto de recolha válido.' });

  const atual = await doacaoModel.obter(id);
  if (!atual || atual.utilizador_id !== req.utilizador.id) {
    return res.status(404).json({ erro: 'Doação não encontrada.' });
  }
  if (atual.estado !== 'aprovada') {
    return res.status(409).json({ erro: 'Só pode escolher o ponto de recolha de uma doação aprovada.' });
  }
  const ponto = await pontoRecolhaModel.obter(pontoId);
  if (!ponto) return res.status(404).json({ erro: 'Ponto de recolha não encontrado.' });

  await doacaoModel.definirPontoRecolha(id, pontoId);
  res.json({ doacao: await doacaoModel.obter(id) });
}

// POST /entregas/validar { codigo } — gestor lê o QR Code no ponto de recolha
/** GET /entregas/:codigo — consulta (sem alterar) a doação de um QR Code. */
async function consultarEntrega(req, res) {
  const codigo = String(req.params.codigo || '').trim().replace(/^NUEVE:/i, '');
  const doacao = codigo ? await doacaoModel.obterPorCodigo(codigo) : null;
  if (!doacao) return res.status(404).json({ erro: 'QR Code inválido ou desconhecido.' });
  res.json({ doacao });
}

async function validarEntrega(req, res) {
  // o QR Code contém "NUEVE:<codigo>"; também se aceita só o código
  const codigo = String((req.body || {}).codigo || '').trim().replace(/^NUEVE:/i, '');
  if (!codigo) return res.status(400).json({ erro: 'Indique o código lido no QR Code.' });

  const doacao = await doacaoModel.obterPorCodigo(codigo);
  if (!doacao) return res.status(404).json({ erro: 'QR Code inválido ou desconhecido.' });
  if (doacao.estado === 'entregue') {
    return res.status(409).json({ erro: 'Esta doação já foi entregue.', doacao });
  }
  if (doacao.estado !== 'aprovada') {
    return res.status(409).json({ erro: 'Esta doação ainda não foi aprovada.', doacao });
  }

  await doacaoModel.alterarEstado(doacao.id, 'entregue', MENSAGENS_POR_DEFEITO.entregue);
  res.json({ doacao: await doacaoModel.obter(doacao.id), pontos_atribuidos: PONTOS_POR_ENTREGA });
}

module.exports = {
  listar,
  obterUma,
  enviarFotografias,
  submeter,
  alterarEstado,
  escolherPontoRecolha,
  consultarEntrega,
  validarEntrega,
};
