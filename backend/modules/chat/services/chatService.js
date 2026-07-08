const Message = require('../models/message');

const saveMessage = async ({ conversationId, bookingId, senderId, receiverId, content, metadata = {} }) => {
  return Message.create({
    conversationId,
    bookingId,
    senderId,
    receiverId,
    content,
    metadata,
  });
};

const getMessagesByBooking = async (bookingId) => {
  return Message.find({ bookingId: Number(bookingId) }).sort({ createdAt: 1 }).lean();
};

const getMessagesByConversation = async (conversationId) => {
  return Message.find({ conversationId }).sort({ createdAt: 1 }).lean();
};

module.exports = { saveMessage, getMessagesByBooking, getMessagesByConversation };
