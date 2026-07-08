const express = require('express');
const { authMiddleware, roleMiddleware } = require('../../../common/middleware/auth');
const {
  createServiceRequestController,
  getServiceRequestController,
  listServiceRequestsController,
  updateServiceRequestController,
  closeServiceRequestController,
  deleteServiceRequestController,
} = require('../controllers/serviceRequestController');
const {
  placeBidController,
  getBidController,
  getBidsForRequestController,
  getBidsForProviderController,
  acceptBidController,
  rejectBidController,
} = require('../controllers/bidController');

const router = express.Router();

router.get('/', listServiceRequestsController);
router.get('/provider/bids', authMiddleware, roleMiddleware(['provider']), getBidsForProviderController);
router.get('/bid/:id', getBidController);
router.patch('/bid/:id/accept', authMiddleware, roleMiddleware(['client']), acceptBidController);
router.patch('/bid/:id/reject', authMiddleware, roleMiddleware(['client']), rejectBidController);

router.get('/:serviceRequestId/bids', getBidsForRequestController);
router.post('/:serviceRequestId/bids', authMiddleware, roleMiddleware(['provider']), placeBidController);

router.post('/', authMiddleware, roleMiddleware(['client']), createServiceRequestController);
router.patch('/:id/close', authMiddleware, roleMiddleware(['client']), closeServiceRequestController);
router.patch('/:id', authMiddleware, roleMiddleware(['client']), updateServiceRequestController);
router.delete('/:id', authMiddleware, roleMiddleware(['client']), deleteServiceRequestController);
router.get('/:id', getServiceRequestController);

module.exports = router;
