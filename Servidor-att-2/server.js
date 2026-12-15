require('dotenv').config();
const express = require('express');
const cors = require('cors');
const multer = require('multer');
const routes = require('./src/routes');
const db = require('./src/db');
const { PASTA_UPLOADS } = require('./src/middleware/upload');

const app = express();

app.use(cors());
app.use(express.json());

// Fotografias enviadas pela app: http://<servidor>:3000/uploads/<ficheiro>
app.use('/uploads', express.static(PASTA_UPLOADS));

app.get('/', (req, res) => res.json({ ok: true, servico: 'Nuevé ReWare API', versao: 'beta' }));
app.use(routes);

app.use((req, res) => {
  res.status(404).json({ erro: 'Rota não encontrada.' });
});

app.use((err, req, res, next) => {
  if (err.type === 'entity.parse.failed') {
    return res.status(400).json({ erro: 'JSON inválido.' });
  }
  if (err instanceof multer.MulterError) {
    const msg = err.code === 'LIMIT_FILE_SIZE'
      ? 'Cada fotografia pode ter no máximo 6 MB.'
      : 'Pode enviar no máximo 4 fotografias.';
    return res.status(400).json({ erro: msg });
  }
  if (err.status === 400) {
    return res.status(400).json({ erro: err.message });
  }
  console.error(err);
  // Problemas da base de dados: mensagem clara (aparece também na app)
  const problema = explicarErroBD(err);
  if (problema) {
    console.error('\n>>> ' + problema + '\n');
    return res.status(500).json({ erro: problema });
  }
  // Versão beta: mostra o motivo técnico para ajudar a encontrar o problema
  const detalhe = [err.code, err.sqlMessage || err.message].filter(Boolean).join(' · ');
  console.error('\n>>> Erro não previsto: ' + detalhe + '\n');
  res.status(500).json({ erro: 'Erro interno do servidor: ' + detalhe });
});

/** Traduz os erros mais comuns do MySQL para português (ou null). */
function explicarErroBD(err) {
  const codigo = err && (err.code || (err.errors && err.errors[0] && err.errors[0].code));
  switch (codigo) {
    case 'ECONNREFUSED':
      return 'Base de dados: o MySQL não está ligado (porta 3306). Ligue o MySQL Server e reinicie o servidor.';
    case 'ER_ACCESS_DENIED_ERROR':
      return 'Base de dados: password do MySQL errada. Corrija DB_PASSWORD no ficheiro .env e reinicie o servidor.';
    case 'ER_BAD_DB_ERROR':
      return 'Base de dados: a base "nuevereware" não existe. Corra SQL/create.sql e SQL/populate.sql no Workbench.';
    case 'ER_NO_SUCH_TABLE':
      return 'Base de dados: falta uma tabela ou view (' + err.sqlMessage + '). Corra de novo SQL/create.sql e SQL/populate.sql.';
    case 'ER_BAD_FIELD_ERROR':
      return 'Base de dados desatualizada (' + err.sqlMessage + '). Corra SQL/alteracoes_beta.sql ou de novo create.sql + populate.sql.';
    case 'ER_DBACCESS_DENIED_ERROR':
    case 'ER_TABLEACCESS_DENIED_ERROR':
      return 'Base de dados: o utilizador do MySQL não tem permissão (' + err.sqlMessage + '). Use DB_USER=root.';
    case 'ER_NOT_SUPPORTED_AUTH_MODE':
      return 'Base de dados: o MySQL usa um tipo de password antigo. Confirme DB_USER/DB_PASSWORD no .env.';
    case 'ETIMEDOUT':
    case 'ENOTFOUND':
      return 'Base de dados: não foi possível chegar ao MySQL em ' + (process.env.DB_HOST || 'localhost') + ':' + (process.env.DB_PORT || 3306) + '. Confirme DB_HOST e DB_PORT no .env.';
    default:
      return null;
  }
}

const PORT = process.env.PORT || 3000;
// 0.0.0.0 = aceita ligações de outros aparelhos da mesma rede (o telemóvel)
app.listen(PORT, '0.0.0.0', () => {
  console.log(`API a correr em http://localhost:${PORT} (versão beta, server.js de 12/12)`);
  // Verifica logo a ligação ao MySQL, para não se descobrir só na app
  db.query('SELECT COUNT(*) AS n FROM utilizador')
    .then(([rows]) => console.log(`MySQL ligado: ${rows[0].n} utilizadores na base de dados.`))
    .catch((err) => {
      console.error('\n>>> ' + (explicarErroBD(err) || 'Erro ao ligar ao MySQL: ' + err.message));
      console.error('    (.env: DB_HOST=' + (process.env.DB_HOST || 'localhost') +
        ' DB_PORT=' + (process.env.DB_PORT || 3306) +
        ' DB_USER=' + (process.env.DB_USER || 'root') +
        ' DB_NAME=' + (process.env.DB_NAME || 'nuevereware') +
        ' DB_PASSWORD ' + (process.env.DB_PASSWORD ? 'preenchida' : 'VAZIA — falta o ficheiro .env?') + ')\n');
    });
});