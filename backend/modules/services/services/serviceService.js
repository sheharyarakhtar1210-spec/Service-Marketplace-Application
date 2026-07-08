const prisma = require('../../../common/prisma');

const createService = async (providerId, data) => {
  return prisma.service.create({
    data: { providerId, ...data },
  });
};

const getServiceById = async (id) => {
  return prisma.service.findUnique({
    where: { id },
    include: { provider: true },
  });
};

const updateService = async (id, providerId, data) => {
  return prisma.service.updateMany({
    where: { id, providerId },
    data,
  });
};

const deleteService = async (id, providerId) => {
  return prisma.service.deleteMany({
    where: { id, providerId },
  });
};

const listServices = async (filters = {}) => {
  const { category, search, pricingType, providerId } = filters;
  const where = { isActive: true };

  if (category) where.category = category;
  if (pricingType) where.pricingType = pricingType;
  if (providerId) where.providerId = Number(providerId);
  if (search) {
    where.OR = [
      { title: { contains: search, mode: 'insensitive' } },
      { description: { contains: search, mode: 'insensitive' } },
    ];
  }

  return prisma.service.findMany({
    where,
    include: { provider: true },
    orderBy: { createdAt: 'desc' },
  });
};

module.exports = { createService, getServiceById, updateService, deleteService, listServices };
