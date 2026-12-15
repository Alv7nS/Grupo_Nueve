const jwt = require('jsonwebtoken');

// Segredo usado para assinar os tokens. Em produção definir JWT_SECRET no .env.
const SEGREDO = process.env.JWT_SECRET || 'nueve-reware-segredo-de-desenvolvimento';
const VALIDADE = '7d';

// Cria o token de sessão devolvido no login e no registo
function gerarToken(utilizador) {
  return jwt.sign({ id: utilizador.id, tipo: utilizador.tipo }, SEGREDO, {
    expiresIn: VALIDADE,
  });
}

// Exige o cabeçalho "Authorization: Bearer <token>" válido.
// Se estiver tudo bem, guarda { id, tipo } em req.utilizador.
function autenticar(req, res, next) {
  const [esquema, token] = String(req.headers.authorization || '').split(' ');
  if (esquema !== 'Bearer' || !token) {
    return res.status(401).json({ erro: 'Sessão em falta. Inicie sessão novamente.' });
  }
  try {
    const dados = jwt.verify(token, SEGREDO);
    req.utilizador = { id: dados.id, tipo: dados.tipo };
    next();
  } catch (err) {
    return res.status(401).json({ erro: 'Sessão expirada. Inicie sessão novamente.' });
  }
}

// Só deixa passar utilizadores do tipo "gestor"
function soGestor(req, res, next) {
  if (!req.utilizador || req.utilizador.tipo !== 'gestor') {
    return res
      .status(403)
      .json({ erro: 'Apenas a equipa de gestão pode fazer esta operação.' });
  }
  next();
}

module.exports = { gerarToken, autenticar, soGestor };
