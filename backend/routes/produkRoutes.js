const express = require('express');
const router = express.Router();
const produkController = require('../controllers/produkController');
const { verifyToken, verifyMitra } = require('../middleware/authMiddleware');

router.get('/mitra/:id_mitra', produkController.getProdukByMitra);
router.get('/:id', produkController.getProdukById);

// Mitra routes
router.post('/', verifyToken, verifyMitra, produkController.addProduk);
router.put('/:id', verifyToken, verifyMitra, produkController.updateProduk);
router.delete('/:id', verifyToken, verifyMitra, produkController.deleteProduk);

module.exports = router;
