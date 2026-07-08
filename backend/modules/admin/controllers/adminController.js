const { listUsers, getUser, updateUser, listServices, updateService, listBookings, listPayments, listDisputes, resolveDispute } = require('../services/adminService');

const getUsersController = async (req, res) => {
  try {
    const users = await listUsers(req.query);
    res.json(users);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const getUserController = async (req, res) => {
  try {
    const user = await getUser(req.params.id);
    if (!user) return res.status(404).json({ message: 'User not found' });
    res.json(user);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const updateUserController = async (req, res) => {
  try {
    const user = await updateUser(req.params.id, req.body);
    res.json(user);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const getServicesController = async (req, res) => {
  try {
    const services = await listServices(req.query);
    res.json(services);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const updateServiceController = async (req, res) => {
  try {
    const service = await updateService(req.params.id, req.body);
    res.json(service);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const getBookingsController = async (req, res) => {
  try {
    const bookings = await listBookings(req.query);
    res.json(bookings);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const getPaymentsController = async (req, res) => {
  try {
    const payments = await listPayments(req.query);
    res.json(payments);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const getDisputesController = async (req, res) => {
  try {
    const disputes = await listDisputes(req.query);
    res.json(disputes);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const resolveDisputeController = async (req, res) => {
  try {
    const { resolution } = req.body;
    if (!resolution) return res.status(400).json({ message: 'Resolution text required' });
    const dispute = await resolveDispute(req.params.id, resolution);
    res.json(dispute);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

module.exports = {
  getUsersController,
  getUserController,
  updateUserController,
  getServicesController,
  updateServiceController,
  getBookingsController,
  getPaymentsController,
  getDisputesController,
  resolveDisputeController,
};
