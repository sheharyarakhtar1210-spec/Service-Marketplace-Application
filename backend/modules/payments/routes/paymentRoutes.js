const express = require('express');
const { authMiddleware, roleMiddleware } = require('../../../common/middleware/auth');
const { getPaymentController, releaseEscrowController, refundEscrowController } = require('../controllers/paymentController');
const router = express.Router();

router.get('/booking/:bookingId', authMiddleware, getPaymentController);
router.patch('/booking/:bookingId/release', authMiddleware, roleMiddleware(['provider', 'admin']), releaseEscrowController);
router.patch('/booking/:bookingId/refund', authMiddleware, roleMiddleware(['admin']), refundEscrowController);

module.exports = router;
