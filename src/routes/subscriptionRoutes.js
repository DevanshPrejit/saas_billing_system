const express = require('express');
const router = express.Router();
const subscriptionController = require('../controllers/subscriptionController');

// POST /subscriptions
router.post('/', subscriptionController.createSubscription);

// GET /subscriptions/active
router.get('/active', subscriptionController.getActiveSubscriptions);

// POST /subscriptions/:id/cancel
router.post('/:id/cancel', subscriptionController.cancelSubscription);

module.exports = router;
