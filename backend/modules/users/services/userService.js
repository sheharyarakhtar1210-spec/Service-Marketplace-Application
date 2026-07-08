const prisma = require('../../../common/prisma');

const findUserByPhone = async (phone) => {
  return prisma.user.findUnique({ where: { phone } });
};

const findUserById = async (id) => {
  return prisma.user.findUnique({ where: { id } });
};

const createUser = async ({ phone, role, name, email }) => {
  return prisma.user.create({
    data: { phone, role, name, email },
  });
};

const upsertUserByPhone = async ({ phone, role, name, email }) => {
  return prisma.user.upsert({
    where: { phone },
    update: { role, name, email },
    create: { phone, role, name, email },
  });
};

const updateUserProfile = async (id, data) => {
  return prisma.user.update({
    where: { id },
    data,
  });
};

module.exports = { findUserByPhone, findUserById, createUser, upsertUserByPhone, updateUserProfile };
