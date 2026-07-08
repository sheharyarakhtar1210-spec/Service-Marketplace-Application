const { createBooking, getBookingById, listBookings, updateBookingStatus } = require('../services/bookingService');

const createBookingController = async (req, res) => {
  try {
    const booking = await createBooking(req.user.id, req.body);
    res.status(201).json(booking);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const getBookingController = async (req, res) => {
  try {
    const booking = await getBookingById(Number(req.params.id));
    if (!booking) return res.status(404).json({ message: 'Booking not found' });

    const isAuthorized = [booking.clientId, booking.providerId].includes(req.user.id) || req.user.role === 'admin';
    if (!isAuthorized) return res.status(403).json({ message: 'Not authorized to view this booking' });

    res.json(booking);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const listBookingsController = async (req, res) => {
  try {
    const filters = {};
    if (req.user.role === 'client') filters.clientId = req.user.id;
    if (req.user.role === 'provider') filters.providerId = req.user.id;
    if (req.query.status) filters.status = req.query.status;
    if (req.user.role === 'admin' && req.query.clientId) filters.clientId = req.query.clientId;
    if (req.user.role === 'admin' && req.query.providerId) filters.providerId = req.query.providerId;

    const bookings = await listBookings(filters);
    res.json(bookings);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const updateBookingStatusController = async (req, res) => {
  try {
    const updated = await updateBookingStatus(Number(req.params.id), req.user.id, req.user.role, req.body.status);
    res.json(updated);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

module.exports = { createBookingController, getBookingController, listBookingsController, updateBookingStatusController };
