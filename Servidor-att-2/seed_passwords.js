// seed_passwords.js
// Corre DEPOIS de create.sql e populate.sql.
// Define a password "password123" (com bcrypt) em todos os utilizadores de teste.
//
// Uso (na pasta do servidor):
//   npm install            (já instala bcrypt, mysql2 e dotenv)
//   npm run seed           (usa os dados do .env)

const bcrypt = require('bcrypt');
const mysql = require('mysql2/promise');

require('dotenv').config(); // lê DB_USER, DB_PASSWORD... do .env

(async () => {
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'nuevereware',
  });

  const hash = await bcrypt.hash('password123', 10);
  const [res] = await conn.execute(
    "UPDATE utilizador SET password_hash = ? WHERE password_hash = 'POR_GERAR'",
    [hash]
  );
  console.log(`Passwords definidas em ${res.affectedRows} utilizadores.`);
  await conn.end();
})().catch((err) => {
  console.error(err);
  process.exit(1);
});
