const ordsClient = require('../config/ordsClient');

const generateInvoice = async ({ p_subscription_id }) => {
  const payload = {
    subscriptionId: p_subscription_id
  };

  const response = await ordsClient.post('/invoices/generate', payload);
  return response.data.invoiceId;
};

const getPendingInvoices = async () => {
  const response = await ordsClient.get('/invoices/pending');
  // ORDS collection datasets are usually located in the 'items' array
  return response.data.items || response.data;
};

module.exports = {
  generateInvoice,
  getPendingInvoices
};
