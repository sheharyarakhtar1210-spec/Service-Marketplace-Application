const prisma = require('../../../common/prisma');

const createNotification = async ({ userId, type, title, message, relatedId, relatedType, data = {} }) => {
  return prisma.notification.create({
    data: {
      userId: Number(userId),
      type,
      title,
      message,
      relatedId: relatedId ? Number(relatedId) : null,
      relatedType,
      data: JSON.stringify(data),
    },
  });
};

const getNotifications = async (userId) => {
  return prisma.notification.findMany({
    where: { userId: Number(userId) },
    orderBy: { createdAt: 'desc' },
  });
};

const getUnreadNotifications = async (userId) => {
  return prisma.notification.findMany({
    where: { userId: Number(userId), read: false },
    orderBy: { createdAt: 'desc' },
  });
};

const markAsRead = async (id) => {
  return prisma.notification.update({
    where: { id: Number(id) },
    data: { read: true, readAt: new Date() },
  });
};

const markAllAsRead = async (userId) => {
  return prisma.notification.updateMany({
    where: { userId: Number(userId), read: false },
    data: { read: true, readAt: new Date() },
  });
};

const deleteNotification = async (id) => {
  return prisma.notification.delete({ where: { id: Number(id) } });
};

module.exports = {
  createNotification,
  getNotifications,
  getUnreadNotifications,
  markAsRead,
  markAllAsRead,
  deleteNotification,
};
