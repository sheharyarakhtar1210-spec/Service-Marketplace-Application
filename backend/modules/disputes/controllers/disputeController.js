const { createDispute, getDisputeById, listDisputesForUser } = require('../services/disputeService');

const createDisputeController = async (req, res) => {
  try {
    const { bookingId, title, description } = req.body;
    if (!bookingId || !title || !description) {
      return res.status(400).json({ message: 'bookingId, title, and description are required' });
    }

    const dispute = await createDispute({
      bookingId,
      raisedById: req.user.id,
      title,
      description,
    });

    res.status(201).json(dispute);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const getDisputeController = async (req, res) => {
  try {
    const dispute = await getDisputeById(Number(req.params.id));
    if (!dispute) return res.status(404).json({ message: 'Dispute not found' });

    const allowed = [dispute.raisedById, dispute.providerId].includes(req.user.id) || req.user.role === 'admin';
    if (!allowed) return res.status(403).json({ message: 'Unauthorized' });

    res.json(dispute);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const listDisputesController = async (req, res) => {
  try {
    const disputes = await listDisputesForUser(req.user.id);
    res.json(disputes);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

module.exports = { createDisputeController, getDisputeController, listDisputesController };
