const invoiceService = require('../services/invoiceService');
const { sendSuccess } = require('../utils/response');

const generateInvoice = async (req, res, next) => {
  try {
    const { subscriptionId } = req.body;

    // Basic validation
    if (!subscriptionId) {
      const error = new Error('Missing required field: subscriptionId');
      error.status = 400;
      throw error;
    }

    const invoiceId = await invoiceService.generateInvoice({
      p_subscription_id: subscriptionId
    });

    sendSuccess(res, { invoiceId, subscriptionId }, 'Invoice generated successfully', 201);
  } catch (err) {
    next(err);
  }
};

const getPendingInvoices = async (req, res, next) => {
  try {
    const invoices = await invoiceService.getPendingInvoices();
    sendSuccess(res, invoices, 'Pending invoices fetched successfully');
  } catch (err) {
    next(err);
  }
};

module.exports = {
  generateInvoice,
  getPendingInvoices
};
