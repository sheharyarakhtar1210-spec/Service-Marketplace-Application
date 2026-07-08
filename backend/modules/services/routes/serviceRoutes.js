const express = require('express');
const {
  createServiceController,
  getServiceController,
  updateServiceController,
  deleteServiceController,
  listServicesController,
} = require('../controllers/serviceController');
const { authMiddleware, roleMiddleware } = require('../../../common/middleware/auth');
const router = express.Router();

router.get('/', listServicesController);
router.get('/:id', getServiceController);
router.post('/', authMiddleware, roleMiddleware(['provider']), createServiceController);
router.put('/:id', authMiddleware, roleMiddleware(['provider']), updateServiceController);
router.delete('/:id', authMiddleware, roleMiddleware(['provider']), deleteServiceController);

module.exports = router;
