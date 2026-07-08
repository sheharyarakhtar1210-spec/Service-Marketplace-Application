const { createNotification } = require('../modules/notifications/services/notificationService');

const notificationEvents = {
  BOOKING_CREATED: 'booking_created',
  BOOKING_ACCEPTED: 'booking_accepted',
  BOOKING_IN_PROGRESS: 'booking_in_progress',
  BOOKING_COMPLETED: 'booking_completed',
  BOOKING_CLOSED: 'booking_closed',
  CHAT_MESSAGE: 'chat_message',
  BID_RECEIVED: 'bid_received',
  BID_ACCEPTED: 'bid_accepted',
  DISPUTE_RAISED: 'dispute_raised',
  DISPUTE_RESOLVED: 'dispute_resolved',
};

const emitNotification = async (userId, type, title, message, relatedId, relatedType, data = {}) => {
  try {
    return await createNotification({
      userId,
      type,
      title,
      message,
      relatedId,
      relatedType,
      data,
    });
  } catch (error) {
    console.error('Failed to emit notification:', error.message);
  }
};

const notifyBookingCreated = async (booking) => {
  const message = `New booking created for ${booking.amount} ${booking.currency}`;
  await emitNotification(
    booking.providerId,
    notificationEvents.BOOKING_CREATED,
    'New Service Booking',
    message,
    booking.id,
    'booking',
    { serviceId: booking.serviceId }
  );
};

const notifyBookingStatusChange = async (booking, newStatus) => {
  const statusMessages = {
    ACCEPTED: 'Your booking has been accepted',
    IN_PROGRESS: 'Service is now in progress',
    COMPLETED: 'Service has been completed',
    CLOSED: 'Booking has been closed',
  };

  const eventType = `booking_${newStatus.toLowerCase()}`;
  const message = statusMessages[newStatus] || `Booking status changed to ${newStatus}`;

  await Promise.all([
    emitNotification(booking.clientId, eventType, 'Booking Status Update', message, booking.id, 'booking'),
    emitNotification(booking.providerId, eventType, 'Booking Status Update', message, booking.id, 'booking'),
  ]);
};

const notifyBidReceived = async (bid, serviceRequest) => {
  const message = `New bid of ${bid.proposedPrice} ${bid.currency} on your service request`;
  await emitNotification(
    serviceRequest.clientId,
    notificationEvents.BID_RECEIVED,
    'New Bid Received',
    message,
    bid.id,
    'bid',
    { serviceRequestId: serviceRequest.id }
  );
};

const notifyBidAccepted = async (bid) => {
  const message = `Your bid of ${bid.proposedPrice} ${bid.currency} has been accepted`;
  await emitNotification(
    bid.providerId,
    notificationEvents.BID_ACCEPTED,
    'Bid Accepted',
    message,
    bid.id,
    'bid'
  );
};

const notifyDisputeRaised = async (dispute) => {
  const message = `A dispute has been raised on booking #${dispute.bookingId}`;
  await emitNotification(
    dispute.providerId,
    notificationEvents.DISPUTE_RAISED,
    'Dispute Raised',
    message,
    dispute.id,
    'dispute'
  );
};

const notifyDisputeResolved = async (dispute) => {
  const message = `Dispute #${dispute.id} has been resolved: ${dispute.resolution}`;
  await Promise.all([
    emitNotification(dispute.raisedById, notificationEvents.DISPUTE_RESOLVED, 'Dispute Resolved', message, dispute.id, 'dispute'),
    emitNotification(dispute.providerId, notificationEvents.DISPUTE_RESOLVED, 'Dispute Resolved', message, dispute.id, 'dispute'),
  ]);
};

const notifyChatMessage = async (message, receiver) => {
  const senderName = message.senderName || 'Unknown';
  await emitNotification(
    receiver,
    notificationEvents.CHAT_MESSAGE,
    `Message from ${senderName}`,
    message.content,
    message.bookingId,
    'booking'
  );
};

module.exports = {
  notificationEvents,
  emitNotification,
  notifyBookingCreated,
  notifyBookingStatusChange,
  notifyBidReceived,
  notifyBidAccepted,
  notifyDisputeRaised,
  notifyDisputeResolved,
  notifyChatMessage,
};
