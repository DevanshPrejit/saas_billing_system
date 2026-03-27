const express = require('express');
const router = express.Router();
const invoiceController = require('../controllers/invoiceController');

// POST /invoices/generate
router.post('/generate', invoiceController.generateInvoice);

// GET /invoices/pending
router.get('/pending', invoiceController.getPendingInvoices);

module.exports = router;
