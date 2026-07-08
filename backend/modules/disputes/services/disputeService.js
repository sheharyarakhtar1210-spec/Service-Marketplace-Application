const prisma = require('../../../common/prisma');

const createDispute = async ({ bookingId, raisedById, title, description }) => {
  const booking = await prisma.booking.findUnique({ where: { id: Number(bookingId) } });
  if (!booking) throw new Error('Booking not found');
  if (booking.clientId !== raisedById && booking.providerId !== raisedById) {
    throw new Error('Only participants of the booking can raise a dispute');
  }

  return prisma.dispute.create({
    data: {
      bookingId: booking.id,
      raisedById,
      providerId: booking.providerId,
      title,
      description,
      status: 'OPEN',
    },
  });
};

const getDisputeById = async (id) => {
  return prisma.dispute.findUnique({
    where: { id },
    include: { booking: true, raisedBy: true, resolvedBy: true },
  });
};

const listDisputesForUser = async (userId) => {
  return prisma.dispute.findMany({
    where: {
      OR: [
        { raisedById: Number(userId) },
        { providerId: Number(userId) },
      ],
    },
    include: { booking: true, raisedBy: true, resolvedBy: true },
    orderBy: { createdAt: 'desc' },
  });
};

const listDisputes = async (filters = {}) => {
  const where = {};
  if (filters.status) where.status = filters.status;
  if (filters.bookingId) where.bookingId = Number(filters.bookingId);
  if (filters.providerId) where.providerId = Number(filters.providerId);
  if (filters.raisedById) where.raisedById = Number(filters.raisedById);

  return prisma.dispute.findMany({
    where,
    include: { booking: true, raisedBy: true, resolvedBy: true },
    orderBy: { createdAt: 'desc' },
  });
};

const resolveDispute = async ({ disputeId, resolvedById, resolution, status = 'RESOLVED' }) => {
  const dispute = await prisma.dispute.findUnique({ where: { id: Number(disputeId) } });
  if (!dispute) throw new Error('Dispute not found');

  return prisma.dispute.update({
    where: { id: dispute.id },
    data: {
      status,
      resolution,
      resolvedById: Number(resolvedById),
      resolvedAt: new Date(),
    },
  });
};

module.exports = { createDispute, getDisputeById, listDisputesForUser, listDisputes, resolveDispute };
