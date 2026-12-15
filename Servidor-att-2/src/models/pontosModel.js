const db = require('../db');

// Histórico de pontos de um utilizador (mais recentes primeiro)
async function listarMovimentos(utilizadorId) {
  const [rows] = await db.query(
    `SELECT id, doacao_id, descricao, quantidade, criado_em
       FROM entrada_pontos
      WHERE utilizador_id = ?
      ORDER BY criado_em DESC, id DESC`,
    [utilizadorId]
  );
  return rows.map((m) => ({
    id: m.id,
    doacao_id: m.doacao_id,
    descricao: m.descricao,
    quantidade: Number(m.quantidade),
    data: m.criado_em instanceof Date ? m.criado_em.toISOString() : m.criado_em,
  }));
}

module.exports = { listarMovimentos };
