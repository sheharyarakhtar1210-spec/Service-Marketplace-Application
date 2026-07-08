const { getPaymentByBookingId, releaseEscrow, refundEscrow } = require('../services/paymentService');
const prisma = require('../../../common/prisma');

const getPaymentController = async (req, res) => {
  try {
    const payment = await getPaymentByBookingId(req.params.bookingId);
    if (!payment) return res.status(404).json({ message: 'Payment not found' });

    const booking = await prisma.booking.findUnique({ where: { id: Number(req.params.bookingId) } });
    if (!booking) return res.status(404).json({ message: 'Booking not found' });

    const allowed = [booking.clientId, booking.providerId].includes(req.user.id) || req.user.role === 'admin';
    if (!allowed) return res.status(403).json({ message: 'Not authorized to view this payment' });

    res.json(payment);
  } catch (error) {
    res.status(500).json({ message: 'Failed to get payment', error: error.message });
  }
};

const releaseEscrowController = async (req, res) => {
  try {
    const booking = await prisma.booking.findUnique({ where: { id: Number(req.params.bookingId) } });
    if (!booking) return res.status(404).json({ message: 'Booking not found' });
    if (req.user.role === 'provider' && booking.providerId !== req.user.id) {
      return res.status(403).json({ message: 'Provider not authorized to release this escrow' });
    }

    const payment = await releaseEscrow(req.params.bookingId);
    res.json(payment);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const refundEscrowController = async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ message: 'Only admin can refund escrow' });
    const payment = await refundEscrow(req.params.bookingId);
    res.json(payment);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

module.exports = { getPaymentController, releaseEscrowController, refundEscrowController };
