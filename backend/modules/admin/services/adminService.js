const prisma = require('../../../common/prisma');

const listUsers = async (filters = {}) => {
  const where = {};
  if (filters.role) where.role = filters.role;
  if (filters.phone) where.phone = filters.phone;
  return prisma.user.findMany({ where, orderBy: { createdAt: 'desc' } });
};

const getUser = async (id) => {
  return prisma.user.findUnique({ where: { id: Number(id) } });
};

const updateUser = async (id, data) => {
  return prisma.user.update({ where: { id: Number(id) }, data });
};

const listServices = async (filters = {}) => {
  const where = {};
  if (filters.category) where.category = filters.category;
  if (filters.isActive !== undefined) where.isActive = filters.isActive === 'true';
  return prisma.service.findMany({ where, include: { provider: true }, orderBy: { createdAt: 'desc' } });
};

const updateService = async (id, data) => {
  return prisma.service.update({ where: { id: Number(id) }, data });
};

const listBookings = async (filters = {}) => {
  const where = {};
  if (filters.status) where.status = filters.status;
  if (filters.clientId) where.clientId = Number(filters.clientId);
  if (filters.providerId) where.providerId = Number(filters.providerId);
  return prisma.booking.findMany({ where, include: { service: true, client: true, provider: true, payment: true }, orderBy: { createdAt: 'desc' } });
};

const listPayments = async (filters = {}) => {
  const where = {};
  if (filters.bookingId) where.bookingId = Number(filters.bookingId);
  if (filters.status) where.status = filters.status;
  return prisma.payment.findMany({ where, orderBy: { createdAt: 'desc' } });
};

const listDisputes = async (filters = {}) => {
  const where = {};
  if (filters.status) where.status = filters.status;
  if (filters.bookingId) where.bookingId = Number(filters.bookingId);
  if (filters.providerId) where.providerId = Number(filters.providerId);
  if (filters.raisedById) where.raisedById = Number(filters.raisedById);
  return prisma.dispute.findMany({ where, include: { booking: true, raisedBy: true, resolvedBy: true }, orderBy: { createdAt: 'desc' } });
};

const resolveDispute = async (id, resolution) => {
  return prisma.dispute.update({
    where: { id: Number(id) },
    data: {
      status: 'RESOLVED',
      resolution,
      resolvedAt: new Date(),
    },
  });
};

module.exports = { listUsers, getUser, updateUser, listServices, updateService, listBookings, listPayments, listDisputes, resolveDispute };
