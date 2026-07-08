const prisma = require('../../../common/prisma');

const placeBid = async (serviceRequestId, providerId, data) => {
  const { proposedPrice, description } = data;
  if (!proposedPrice) throw new Error('proposedPrice is required');

  const request = await prisma.serviceRequest.findUnique({
    where: { id: Number(serviceRequestId) },
  });
  if (!request) throw new Error('Service request not found');
  if (request.status !== 'OPEN') throw new Error('Service request is not open for bids');

  const existingBid = await prisma.bid.findFirst({
    where: { serviceRequestId: Number(serviceRequestId), providerId: Number(providerId) },
  });
  if (existingBid) throw new Error('You have already bid on this request');

  return prisma.bid.create({
    data: {
      serviceRequestId: Number(serviceRequestId),
      providerId: Number(providerId),
      proposedPrice: Number(proposedPrice),
      description,
      status: 'PENDING',
    },
    include: { provider: true, serviceRequest: true },
  });
};

const getBidById = async (id) => {
  return prisma.bid.findUnique({
    where: { id: Number(id) },
    include: { provider: true, serviceRequest: { include: { client: true } } },
  });
};

const getBidsForRequest = async (serviceRequestId) => {
  return prisma.bid.findMany({
    where: { serviceRequestId: Number(serviceRequestId) },
    include: { provider: true },
    orderBy: { createdAt: 'desc' },
  });
};

const getBidsForProvider = async (providerId) => {
  return prisma.bid.findMany({
    where: { providerId: Number(providerId) },
    include: { serviceRequest: { include: { client: true } } },
    orderBy: { createdAt: 'desc' },
  });
};

const acceptBid = async (bidId, clientId) => {
  const bid = await prisma.bid.findUnique({
    where: { id: Number(bidId) },
    include: { serviceRequest: true },
  });

  if (!bid) throw new Error('Bid not found');
  if (bid.serviceRequest.clientId !== clientId) throw new Error('Not authorized to accept this bid');
  if (bid.status !== 'PENDING') throw new Error('Bid is not in pending status');
  if (bid.serviceRequest.status !== 'OPEN') throw new Error('Service request is not open');

  return prisma.$transaction([
    prisma.bid.update({
      where: { id: Number(bidId) },
      data: { status: 'ACCEPTED', acceptedAt: new Date() },
    }),
    prisma.serviceRequest.update({
      where: { id: bid.serviceRequestId },
      data: { status: 'ACCEPTED' },
    }),
  ]);
};

const rejectBid = async (bidId, clientId) => {
  const bid = await prisma.bid.findUnique({
    where: { id: Number(bidId) },
    include: { serviceRequest: true },
  });

  if (!bid) throw new Error('Bid not found');
  if (bid.serviceRequest.clientId !== clientId) throw new Error('Not authorized to reject this bid');
  if (bid.status !== 'PENDING') throw new Error('Bid is not in pending status');

  return prisma.bid.update({
    where: { id: Number(bidId) },
    data: { status: 'REJECTED' },
  });
};

module.exports = {
  placeBid,
  getBidById,
  getBidsForRequest,
  getBidsForProvider,
  acceptBid,
  rejectBid,
};
