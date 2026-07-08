// Firebase Cloud Messaging Integration
// In production, initialize Firebase Admin SDK with service account key
// For now, this is a mock implementation

const sendFirebaseNotification = async ({ deviceToken, title, message, data = {} }) => {
  if (!deviceToken) {
    console.log('No device token provided, skipping Firebase notification');
    return null;
  }

  // In production:
  // const admin = require('firebase-admin');
  // const message = {
  //   notification: { title, body: message },
  //   data,
  //   token: deviceToken,
  // };
  // return admin.messaging().send(message);

  console.log(`[Firebase] Sending to ${deviceToken}: ${title} - ${message}`);
  return { messageId: `mock_msg_${Date.now()}` };
};

const sendMultipleNotifications = async (deviceTokens, title, message, data = {}) => {
  return Promise.all(
    deviceTokens.map((token) => sendFirebaseNotification({ deviceToken: token, title, message, data }))
  );
};

module.exports = { sendFirebaseNotification, sendMultipleNotifications };
