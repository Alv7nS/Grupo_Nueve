const db = require('../db');

function formatar(p) {
  return {
    id: p.id,
    nome: p.nome,
    morada: p.morada,
    codigo_postal: p.codigo_postal,
    horario: p.horario,
    latitude: Number(p.latitude),
    longitude: Number(p.longitude),
    como_chegar: p.como_chegar,
    contacto: p.contacto,
  };
}

async function listar() {
  const [rows] = await db.query('SELECT * FROM ponto_recolha ORDER BY id');
  return rows.map(formatar);
}

async function obter(id) {
  const [rows] = await db.query('SELECT * FROM ponto_recolha WHERE id = ?', [id]);
  return rows.length ? formatar(rows[0]) : null;
}

module.exports = { listar, obter };