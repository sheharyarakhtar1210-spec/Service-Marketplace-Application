const express = require('express');
const { authMiddleware } = require('../../../common/middleware/auth');
const {
  getNotificationsController,
  getUnreadController,
  markAsReadController,
  markAllAsReadController,
  deleteNotificationController,
} = require('../controllers/notificationController');

const router = express.Router();

router.get('/', authMiddleware, getNotificationsController);
router.get('/unread', authMiddleware, getUnreadController);
router.patch('/:id/read', authMiddleware, markAsReadController);
router.patch('/mark-all/read', authMiddleware, markAllAsReadController);
router.delete('/:id', authMiddleware, deleteNotificationController);

module.exports = router;
