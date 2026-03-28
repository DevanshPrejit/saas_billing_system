const ordsClient = require('../config/ordsClient');

const createSubscription = async ({ p_user_id, p_plan_id }) => {
  const payload = {
    userId: p_user_id,
    planId: p_plan_id
  };

  const response = await ordsClient.post('/subscriptions', payload);
  return response.data.subscriptionId;
};

const cancelSubscription = async (p_subscription_id) => {
  await ordsClient.post(`/subscriptions/${p_subscription_id}/cancel`, {});
  return { subscriptionId: p_subscription_id, status: 'canceled' };
};

const getActiveSubscriptions = async () => {
  const response = await ordsClient.get('/subscriptions/active');
  // ORDS collection datasets are usually located in the 'items' array
  return response.data.items || response.data;
};

module.exports = {
  createSubscription,
  cancelSubscription,
  getActiveSubscriptions
};
