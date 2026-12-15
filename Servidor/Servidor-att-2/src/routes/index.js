const express = require('express');
const auth = require('../controllers/authController');
const doacoes = require('../controllers/doacaoController');
const catalogo = require('../controllers/catalogoController');
const { autenticar, soGestor } = require('../middleware/auth');
const { uploadFotografias } = require('../middleware/upload');

const router = express.Router();

// Encaminha os erros das funções async para o tratador de erros do server.js
const ah = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

// ---- Públicas -------------------------------------------------------------
router.post('/auth/login', ah(auth.login));
router.post('/utilizadores', ah(auth.criarConta));
router.get('/produtos', ah(catalogo.listarProdutos));
router.get('/pontos-recolha', ah(catalogo.listarPontosRecolha));

// ---- Com sessão iniciada (Authorization: Bearer <token>) ------------------
router.get('/utilizadores/me', autenticar, ah(auth.eu));
router.get('/utilizadores/me/pontos', autenticar, ah(auth.meusPontos));

router.get('/doacoes', autenticar, ah(doacoes.listar));
router.post('/doacoes/fotografias', autenticar, uploadFotografias, ah(doacoes.enviarFotografias));
router.post('/doacoes', autenticar, ah(doacoes.submeter));
router.get('/doacoes/:id', autenticar, ah(doacoes.obterUma));
router.patch('/doacoes/:id/ponto-recolha', autenticar, ah(doacoes.escolherPontoRecolha));

// ---- Só gestores ----------------------------------------------------------
router.patch('/doacoes/:id/estado', autenticar, soGestor, ah(doacoes.alterarEstado));
router.get('/entregas/:codigo', autenticar, soGestor, ah(doacoes.consultarEntrega));
router.post('/entregas/validar', autenticar, soGestor, ah(doacoes.validarEntrega));

module.exports = router;
