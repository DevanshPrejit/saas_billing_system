const paymentService = require('../services/paymentService');
const { sendSuccess } = require('../utils/response');

const processPayment = async (req, res, next) => {
  try {
    const { invoiceId, paymentMethodId, amount } = req.body;

    // Basic validation
    if (!invoiceId || !paymentMethodId || !amount) {
      const error = new Error('Missing required fields: invoiceId, paymentMethodId, amount');
      error.status = 400;
      throw error;
    }

    const paymentId = await paymentService.processPayment({
      p_invoice_id: invoiceId,
      p_payment_method_id: paymentMethodId,
      p_amount: amount
    });

    sendSuccess(res, { paymentId, invoiceId, amount }, 'Payment processed successfully', 201);
  } catch (err) {
    next(err);
  }
};

module.exports = {
  processPayment
};
