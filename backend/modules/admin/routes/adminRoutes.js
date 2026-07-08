const express = require('express');
const { roleMiddleware, authMiddleware } = require('../../../common/middleware/auth');
const {
  getUsersController,
  getUserController,
  updateUserController,
  getServicesController,
  updateServiceController,
  getBookingsController,
  getPaymentsController,
  getDisputesController,
  resolveDisputeController,
} = require('../controllers/adminController');

const router = express.Router();

router.use(authMiddleware, roleMiddleware(['admin']));

router.get('/users', getUsersController);
router.get('/users/:id', getUserController);
router.patch('/users/:id', updateUserController);

router.get('/services', getServicesController);
router.patch('/services/:id', updateServiceController);

router.get('/bookings', getBookingsController);
router.get('/payments', getPaymentsController);

router.get('/disputes', getDisputesController);
router.patch('/disputes/:id/resolve', resolveDisputeController);

module.exports = router;
