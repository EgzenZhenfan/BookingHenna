const express = require('express');
const router = express.Router();
const bookingController = require('../controllers/bookingController');
const { verifyToken, verifyMitra } = require('../middleware/authMiddleware');

router.post('/', verifyToken, bookingController.createBooking);
router.get('/user', verifyToken, bookingController.getBookingByUser);
router.get('/mitra', verifyToken, verifyMitra, bookingController.getBookingByMitra);
router.put('/:id/status', verifyToken, verifyMitra, bookingController.updateBookingStatus);

module.exports = router;
