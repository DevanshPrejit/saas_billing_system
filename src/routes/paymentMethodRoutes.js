const express = require('express');
const router = express.Router();
const paymentMethodController = require('../controllers/paymentMethodController');

// POST /payment-methods
router.post('/', paymentMethodController.addPaymentMethod);

module.exports = router;
