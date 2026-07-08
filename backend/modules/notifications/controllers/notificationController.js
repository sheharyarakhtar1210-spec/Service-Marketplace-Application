const { getNotifications, getUnreadNotifications, markAsRead, markAllAsRead, deleteNotification } = require('../services/notificationService');

const getNotificationsController = async (req, res) => {
  try {
    const notifications = await getNotifications(req.user.id);
    res.json(notifications);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const getUnreadController = async (req, res) => {
  try {
    const notifications = await getUnreadNotifications(req.user.id);
    res.json(notifications);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const markAsReadController = async (req, res) => {
  try {
    const notification = await markAsRead(req.params.id);
    res.json(notification);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const markAllAsReadController = async (req, res) => {
  try {
    const result = await markAllAsRead(req.user.id);
    res.json({ message: `${result.count} notifications marked as read` });
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const deleteNotificationController = async (req, res) => {
  try {
    const notification = await deleteNotification(req.params.id);
    res.json(notification);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

module.exports = {
  getNotificationsController,
  getUnreadController,
  markAsReadController,
  markAllAsReadController,
  deleteNotificationController,
};
