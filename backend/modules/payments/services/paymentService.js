const prisma = require('../../../common/prisma');

const getPaymentByBookingId = async (bookingId) => {
  return prisma.payment.findUnique({ where: { bookingId: Number(bookingId) } });
};

const releaseEscrow = async (bookingId) => {
  const booking = await prisma.booking.findUnique({ where: { id: Number(bookingId) } });
  if (!booking) throw new Error('Booking not found');
  if (booking.status !== 'COMPLETED' && booking.status !== 'CLOSED') {
    throw new Error('Booking must be completed before funds are released');
  }

  return prisma.payment.update({
    where: { bookingId: Number(bookingId) },
    data: {
      status: 'RELEASED',
      escrowStatus: 'RELEASED',
      transactionId: `release_tx_${Date.now()}`,
    },
  });
};

const refundEscrow = async (bookingId) => {
  const payment = await prisma.payment.findUnique({ where: { bookingId: Number(bookingId) } });
  if (!payment) throw new Error('Payment not found');
  if (payment.escrowStatus === 'REFUNDED') throw new Error('Payment already refunded');

  return prisma.payment.update({
    where: { bookingId: Number(bookingId) },
    data: {
      status: 'REFUNDED',
      escrowStatus: 'REFUNDED',
      transactionId: `refund_tx_${Date.now()}`,
    },
  });
};

module.exports = { getPaymentByBookingId, releaseEscrow, refundEscrow };
