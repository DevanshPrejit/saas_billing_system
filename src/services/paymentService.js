const ordsClient = require('../config/ordsClient');

const processPayment = async ({ p_invoice_id, p_payment_method_id, p_amount }) => {
  const payload = {
    invoiceId: p_invoice_id,
    paymentMethodId: p_payment_method_id,
    amount: p_amount
  };

  const response = await ordsClient.post('/payments/process', payload);
  return response.data.paymentId;
};

module.exports = {
  processPayment
};
