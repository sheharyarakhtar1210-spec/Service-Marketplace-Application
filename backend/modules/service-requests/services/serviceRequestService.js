const prisma = require('../../../common/prisma');

const createServiceRequest = async (clientId, data) => {
  const { title, description, category, budget, currency = 'USD' } = data;
  if (!title || !description || !category || !budget) {
    throw new Error('title, description, category, and budget are required');
  }

  return prisma.serviceRequest.create({
    data: { clientId, title, description, category, budget, currency, status: 'OPEN' },
  });
};

const getServiceRequestById = async (id) => {
  return prisma.serviceRequest.findUnique({
    where: { id: Number(id) },
    include: { client: true, bids: { include: { provider: true } } },
  });
};

const listServiceRequests = async (filters = {}) => {
  const where = {};
  if (filters.category) where.category = filters.category;
  if (filters.status) where.status = filters.status;
  if (filters.clientId) where.clientId = Number(filters.clientId);
  if (filters.minBudget) where.budget = { gte: Number(filters.minBudget) };
  if (filters.maxBudget) where.budget = { ...where.budget, lte: Number(filters.maxBudget) };

  return prisma.serviceRequest.findMany({
    where,
    include: { client: true, bids: { include: { provider: true } } },
    orderBy: { createdAt: 'desc' },
  });
};

const updateServiceRequest = async (id, clientId, data) => {
  const request = await prisma.serviceRequest.findUnique({ where: { id: Number(id) } });
  if (!request) throw new Error('Service request not found');
  if (request.clientId !== clientId) throw new Error('Not authorized to update this request');

  return prisma.serviceRequest.update({
    where: { id: Number(id) },
    data,
  });
};

const closeServiceRequest = async (id, clientId) => {
  const request = await prisma.serviceRequest.findUnique({ where: { id: Number(id) } });
  if (!request) throw new Error('Service request not found');
  if (request.clientId !== clientId) throw new Error('Not authorized to close this request');

  return prisma.serviceRequest.update({
    where: { id: Number(id) },
    data: { status: 'CLOSED' },
  });
};

const deleteServiceRequest = async (id, clientId) => {
  const request = await prisma.serviceRequest.findUnique({ where: { id: Number(id) } });
  if (!request) throw new Error('Service request not found');
  if (request.clientId !== clientId) throw new Error('Not authorized to delete this request');

  // Delete related bids first to avoid FK constraint errors
  await prisma.bid.deleteMany({ where: { serviceRequestId: Number(id) } });

  return prisma.serviceRequest.delete({ where: { id: Number(id) } });
};

module.exports = {
  createServiceRequest,
  getServiceRequestById,
  listServiceRequests,
  updateServiceRequest,
  closeServiceRequest,
  deleteServiceRequest,
};

