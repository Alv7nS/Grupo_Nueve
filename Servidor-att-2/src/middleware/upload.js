const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const multer = require('multer');

// Pasta onde ficam as fotografias enviadas pela app (servida em /uploads)
const PASTA_UPLOADS = path.join(__dirname, '..', '..', 'uploads');
fs.mkdirSync(PASTA_UPLOADS, { recursive: true });

const EXTENSOES = { 'image/jpeg': '.jpg', 'image/png': '.png', 'image/webp': '.webp', 'image/heic': '.heic' };

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, PASTA_UPLOADS),
  // Nome aleatório: evita nomes repetidos e não expõe o nome original
  filename: (req, file, cb) =>
    cb(null, `${Date.now()}-${crypto.randomBytes(6).toString('hex')}${EXTENSOES[file.mimetype] || '.jpg'}`),
});

const uploadFotografias = multer({
  storage,
  limits: { fileSize: 6 * 1024 * 1024, files: 4 }, // até 4 fotos de 6 MB
  fileFilter: (req, file, cb) => {
    if (EXTENSOES[file.mimetype]) return cb(null, true);
    const erro = new Error('Só são aceites imagens JPG, PNG, WEBP ou HEIC.');
    erro.status = 400;
    cb(erro);
  },
}).array('fotos', 4);

module.exports = { uploadFotografias, PASTA_UPLOADS };
