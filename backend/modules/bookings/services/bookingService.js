const prisma = require('../../../common/prisma');

const createBooking = async (clientId, data) => {
  const { serviceId, scheduledStart, scheduledEnd, details } = data;
  const service = await prisma.service.findUnique({ where: { id: Number(serviceId) } });
  if (!service) throw new Error('Service not found');

  return prisma.booking.create({
    data: {
      clientId,
      providerId: service.providerId,
      serviceId: service.id,
      scheduledStart: scheduledStart ? new Date(scheduledStart) : null,
      scheduledEnd: scheduledEnd ? new Date(scheduledEnd) : null,
      details,
      amount: service.price,
      currency: service.currency,
      status: 'CREATED',
      payment: {
        create: {
          amount: service.price,
          currency: service.currency,
          status: 'HELD',
          escrowStatus: 'HELD',
          transactionId: `mock_tx_${Date.now()}`,
          metadata: JSON.stringify({ createdBy: clientId }),
        },
      },
    },
    include: { payment: true },
  });
};

const getBookingById = async (id) => {
  return prisma.booking.findUnique({
    where: { id },
    include: { service: true, client: true, provider: true, payment: true },
  });
};

const listBookings = async (filters = {}) => {
  const { clientId, providerId, status } = filters;
  const where = {};
  if (clientId) where.clientId = Number(clientId);
  if (providerId) where.providerId = Number(providerId);
  if (status) where.status = status;

  return prisma.booking.findMany({
    where,
    include: { service: true, client: true, provider: true, payment: true },
    orderBy: { createdAt: 'desc' },
  });
};

const updateBookingStatus = async (id, userId, role, status) => {
  const booking = await prisma.booking.findUnique({ where: { id } });
  if (!booking) throw new Error('Booking not found');

  if (role === 'provider' && booking.providerId !== userId) {
    throw new Error('Provider not authorized for this booking');
  }

  if (role === 'client' && booking.clientId !== userId) {
    throw new Error('Client not authorized for this booking');
  }

  const allowedTransitions = {
    CREATED: ['ACCEPTED', 'CLOSED'],
    ACCEPTED: ['IN_PROGRESS', 'CLOSED'],
    IN_PROGRESS: ['COMPLETED', 'CLOSED'],
    COMPLETED: ['CLOSED'],
    CLOSED: [],
  };

  if (!allowedTransitions[booking.status].includes(status)) {
    throw new Error(`Invalid status transition from ${booking.status} to ${status}`);
  }

  return prisma.booking.update({
    where: { id },
    data: { status },
  });
};

module.exports = { createBooking, getBookingById, listBookings, updateBookingStatus };
