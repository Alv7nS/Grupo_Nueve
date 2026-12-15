const db = require('../db');

// Estados aceites (iguais ao ENUM da tabela doacao e ao contrato da API)
const ESTADOS = ['em_avaliacao', 'aprovada', 'recusada', 'entregue'];

// Converte uma linha da view vw_doacoes_detalhe no formato do contrato
function formatar(d, fotografias) {
  return {
    id: d.id,
    utilizador_id: d.utilizador_id,
    nome_peca: d.nome_peca,
    categoria: d.categoria,
    estado_peca: d.estado_peca,
    tecido: d.tecido,
    composicao: d.composicao,
    observacoes: d.observacoes,
    estado: d.estado,
    mensagem_estado: d.mensagem_estado,
    // o código do QR Code só existe depois de a doação ser aprovada
    codigo_qr: d.codigo_qr || null,
    data_submissao:
      d.data_submissao instanceof Date ? d.data_submissao.toISOString() : d.data_submissao,
    doador_nome: d.doador_nome,
    doador_email: d.doador_email,
    ponto_recolha: d.ponto_recolha,
    por_correio: Boolean(d.por_correio),
    fotografias,
  };
}

// Fotografias de várias doações numa só consulta → { doacao_id: [url, ...] }
async function fotografiasPorDoacao(ids) {
  if (!ids.length) return {};
  const [rows] = await db.query(
    'SELECT doacao_id, url FROM fotografia WHERE doacao_id IN (?) ORDER BY id',
    [ids]
  );
  const mapa = {};
  for (const f of rows) {
    (mapa[f.doacao_id] ||= []).push(f.url);
  }
  return mapa;
}

async function comFotografias(rows) {
  const fotos = await fotografiasPorDoacao(rows.map((d) => d.id));
  return rows.map((d) => formatar(d, fotos[d.id] || []));
}

// Doações de um utilizador — mais recentes primeiro
async function listarPorUtilizador(utilizadorId) {
  const [rows] = await db.query(
    `SELECT * FROM vw_doacoes_detalhe
      WHERE utilizador_id = ?
      ORDER BY data_submissao DESC, id DESC`,
    [utilizadorId]
  );
  return comFotografias(rows);
}

// Área do gestor: todas as doações, opcionalmente filtradas por estado
// (as pendentes mais antigas primeiro, para serem avaliadas por ordem)
async function listarTodas(estado) {
  const filtro = estado ? 'WHERE estado = ?' : '';
  const [rows] = await db.query(
    `SELECT * FROM vw_doacoes_detalhe ${filtro}
      ORDER BY data_submissao ASC, id ASC`,
    estado ? [estado] : []
  );
  return comFotografias(rows);
}

// Uma doação pelo id
async function obter(id) {
  const [rows] = await db.query('SELECT * FROM vw_doacoes_detalhe WHERE id = ?', [id]);
  if (!rows.length) return null;
  return (await comFotografias(rows))[0];
}

// Uma doação pelo código do QR Code (leitura no ponto de recolha)
async function obterPorCodigo(codigo) {
  const [rows] = await db.query('SELECT * FROM vw_doacoes_detalhe WHERE codigo_qr = ?', [codigo]);
  if (!rows.length) return null;
  return (await comFotografias(rows))[0];
}

// Insere a doação e as fotografias numa transação (tudo ou nada)
async function criar({ utilizador_id, categoria, estado_peca, tecido, composicao, observacoes, fotografias }) {
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();
    const [res] = await conn.query(
      `INSERT INTO doacao
         (utilizador_id, categoria, estado_peca, tecido, composicao, observacoes, mensagem_estado)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [utilizador_id, categoria, estado_peca, tecido, composicao, observacoes,
        'A equipa está a analisar as fotografias.']
    );
    const id = res.insertId;
    if (fotografias && fotografias.length) {
      // "VALUES ?" com uma lista de listas insere várias linhas de uma vez
      await conn.query('INSERT INTO fotografia (doacao_id, url) VALUES ?', [
        fotografias.map((url) => [id, url]),
      ]);
    }
    await conn.commit();
    return id;
  } catch (err) {
    await conn.rollback();
    throw err; // o controller trata ER_NO_REFERENCED_ROW_2
  } finally {
    conn.release();
  }
}

// Muda o estado com a stored procedure (dá 120 pontos ao passar a "entregue").
// Ao aprovar, gera o código único do QR Code de entrega.
async function alterarEstado(id, estado, mensagem) {
  await db.query('CALL sp_alterar_estado_doacao(?, ?, ?)', [id, estado, mensagem]);
  if (estado === 'aprovada') {
    await db.query(
      "UPDATE doacao SET codigo_qr = COALESCE(codigo_qr, UUID()) WHERE id = ? AND estado = 'aprovada'",
      [id]
    );
  }
}

/** Guarda o ponto de recolha escolhido pelo doador (GPS na app). */
async function definirPontoRecolha(id, pontoId) {
  await db.query('UPDATE doacao SET ponto_recolha_id = ? WHERE id = ?', [pontoId, id]);
}

module.exports = {
  ESTADOS,
  listarPorUtilizador,
  listarTodas,
  obter,
  obterPorCodigo,
  criar,
  alterarEstado,
  definirPontoRecolha,
};
