const { saveMessage, getMessagesByBooking } = require('../services/chatService');

const getChatHistoryController = async (req, res) => {
  try {
    const bookingId = Number(req.params.bookingId);
    if (!bookingId) return res.status(400).json({ message: 'bookingId is required' });

    const messages = await getMessagesByBooking(bookingId);
    res.json(messages);
  } catch (error) {
    res.status(500).json({ message: 'Failed to load chat history', error: error.message });
  }
};

const createMessageController = async (req, res) => {
  try {
    const { bookingId, receiverId, content, metadata } = req.body;
    if (!bookingId || !receiverId || !content) {
      return res.status(400).json({ message: 'bookingId, receiverId, and content are required' });
    }

    const conversationId = `booking-${bookingId}`;
    const message = await saveMessage({
      conversationId,
      bookingId: Number(bookingId),
      senderId: req.user.id,
      receiverId: Number(receiverId),
      content,
      metadata,
    });

    res.status(201).json(message);
  } catch (error) {
    res.status(500).json({ message: 'Failed to send message', error: error.message });
  }
};

module.exports = { getChatHistoryController, createMessageController };
