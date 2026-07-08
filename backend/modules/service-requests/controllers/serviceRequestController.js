const {
  createServiceRequest,
  getServiceRequestById,
  listServiceRequests,
  updateServiceRequest,
  closeServiceRequest,
  deleteServiceRequest,
} = require('../services/serviceRequestService');

const createServiceRequestController = async (req, res) => {
  try {
    const request = await createServiceRequest(req.user.id, req.body);
    res.status(201).json(request);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const getServiceRequestController = async (req, res) => {
  try {
    const request = await getServiceRequestById(req.params.id);
    if (!request) return res.status(404).json({ message: 'Service request not found' });
    res.json(request);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const listServiceRequestsController = async (req, res) => {
  try {
    const requests = await listServiceRequests(req.query);
    res.json(requests);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const updateServiceRequestController = async (req, res) => {
  try {
    const request = await updateServiceRequest(req.params.id, req.user.id, req.body);
    res.json(request);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const closeServiceRequestController = async (req, res) => {
  try {
    const request = await closeServiceRequest(req.params.id, req.user.id);
    res.json(request);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const deleteServiceRequestController = async (req, res) => {
  try {
    await deleteServiceRequest(req.params.id, req.user.id);
    res.json({ message: 'Job post deleted successfully' });
  } catch (error) {
    const status = error.message.includes('Not authorized') ? 403
      : error.message.includes('not found') ? 404 : 500;
    res.status(status).json({ message: error.message });
  }
};

module.exports = {
  createServiceRequestController,
  getServiceRequestController,
  listServiceRequestsController,
  updateServiceRequestController,
  closeServiceRequestController,
  deleteServiceRequestController,
};
