const express = require('express');
const { getChatHistoryController, createMessageController } = require('../controllers/chatController');
const { authMiddleware } = require('../../../common/middleware/auth');
const router = express.Router();

router.get('/history/:bookingId', authMiddleware, getChatHistoryController);
router.post('/messages', authMiddleware, createMessageController);

module.exports = router;
