const { createService, getServiceById, updateService, deleteService, listServices } = require('../services/serviceService');

const createServiceController = async (req, res) => {
  try {
    const providerId = req.user.id;
    const service = await createService(providerId, req.body);
    res.status(201).json(service);
  } catch (error) {
    res.status(500).json({ message: 'Failed to create service', error: error.message });
  }
};

const getServiceController = async (req, res) => {
  try {
    const service = await getServiceById(Number(req.params.id));
    if (!service) return res.status(404).json({ message: 'Service not found' });
    res.json(service);
  } catch (error) {
    res.status(500).json({ message: 'Failed to fetch service', error: error.message });
  }
};

const updateServiceController = async (req, res) => {
  try {
    const providerId = req.user.id;
    const result = await updateService(Number(req.params.id), providerId, req.body);
    if (result.count === 0) return res.status(404).json({ message: 'Service not found or not owned by provider' });
    res.json({ message: 'Service updated successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Failed to update service', error: error.message });
  }
};

const deleteServiceController = async (req, res) => {
  try {
    const providerId = req.user.id;
    const result = await deleteService(Number(req.params.id), providerId);
    if (result.count === 0) return res.status(404).json({ message: 'Service not found or not owned by provider' });
    res.json({ message: 'Service deleted successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Failed to delete service', error: error.message });
  }
};

const listServicesController = async (req, res) => {
  try {
    const services = await listServices(req.query);
    res.json(services);
  } catch (error) {
    res.status(500).json({ message: 'Failed to list services', error: error.message });
  }
};

module.exports = {
  createServiceController,
  getServiceController,
  updateServiceController,
  deleteServiceController,
  listServicesController,
};