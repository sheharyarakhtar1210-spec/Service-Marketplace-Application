const express = require('express');
const {
  createBookingController,
  getBookingController,
  listBookingsController,
  updateBookingStatusController,
} = require('../controllers/bookingController');
const { authMiddleware, roleMiddleware } = require('../../../common/middleware/auth');
const router = express.Router();

router.get('/', authMiddleware, listBookingsController);
router.get('/:id', authMiddleware, getBookingController);
router.post('/', authMiddleware, roleMiddleware(['client']), createBookingController);
router.patch('/:id/status', authMiddleware, roleMiddleware(['provider', 'admin']), updateBookingStatusController);

module.exports = router;
