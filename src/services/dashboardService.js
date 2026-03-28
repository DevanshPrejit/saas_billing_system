const ordsClient = require('../config/ordsClient');

const getDashboardSummary = async () => {
  const response = await ordsClient.get('/dashboard');
  // ORDS collection datasets are usually located in the 'items' array
  return response.data.items || response.data;
};

module.exports = {
  getDashboardSummary
};
