const { placeBid, getBidById, getBidsForRequest, getBidsForProvider, acceptBid, rejectBid } = require('../services/bidService');

const placeBidController = async (req, res) => {
  try {
    const bid = await placeBid(req.params.serviceRequestId, req.user.id, req.body);
    res.status(201).json(bid);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const getBidController = async (req, res) => {
  try {
    const bid = await getBidById(req.params.id);
    if (!bid) return res.status(404).json({ message: 'Bid not found' });
    res.json(bid);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const getBidsForRequestController = async (req, res) => {
  try {
    const bids = await getBidsForRequest(req.params.serviceRequestId);
    res.json(bids);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const getBidsForProviderController = async (req, res) => {
  try {
    const bids = await getBidsForProvider(req.user.id);
    res.json(bids);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

const acceptBidController = async (req, res) => {
  try {
    const results = await acceptBid(req.params.id, req.user.id);
    res.json({ message: 'Bid accepted', bid: results[0], serviceRequest: results[1] });
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

const rejectBidController = async (req, res) => {
  try {
    const bid = await rejectBid(req.params.id, req.user.id);
    res.json(bid);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

module.exports = {
  placeBidController,
  getBidController,
  getBidsForRequestController,
  getBidsForProviderController,
  acceptBidController,
  rejectBidController,
};
