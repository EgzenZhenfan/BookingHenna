const express = require('express');
const router = express.Router();
const mitraController = require('../controllers/mitraController');
const { verifyToken, verifyMitra } = require('../middleware/authMiddleware');

router.get('/', mitraController.getAllMitra);
router.get('/:id', mitraController.getMitraById);
router.put('/profile', verifyToken, verifyMitra, mitraController.updateMitraProfile);

module.exports = router;
