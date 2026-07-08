const express = require('express');
const { authMiddleware } = require('../../../common/middleware/auth');
const { createDisputeController, getDisputeController, listDisputesController } = require('../controllers/disputeController');
const router = express.Router();

router.post('/', authMiddleware, createDisputeController);
router.get('/', authMiddleware, listDisputesController);
router.get('/:id', authMiddleware, getDisputeController);

module.exports = router;
