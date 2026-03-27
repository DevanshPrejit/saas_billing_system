const subscriptionService = require('../services/subscriptionService');
const { sendSuccess } = require('../utils/response');

const createSubscription = async (req, res, next) => {
  try {
    const { userId, planId } = req.body;

    if (!userId || !planId) {
       const error = new Error('Missing required fields: userId, planId');
       error.status = 400;
       throw error;
    }

    const subscriptionId = await subscriptionService.createSubscription({
      p_user_id: userId,
      p_plan_id: planId
    });

    sendSuccess(res, { subscriptionId, userId, planId }, 'Subscription created successfully', 201);
  } catch (err) {
    next(err);
  }
};

const cancelSubscription = async (req, res, next) => {
  try {
    const { id } = req.params;

    const result = await subscriptionService.cancelSubscription(id);

    sendSuccess(res, result, 'Subscription cancelled successfully');
  } catch (err) {
    next(err);
  }
};

const getActiveSubscriptions = async (req, res, next) => {
  try {
    const subscriptions = await subscriptionService.getActiveSubscriptions();
    sendSuccess(res, subscriptions, 'Active subscriptions fetched successfully');
  } catch (err) {
    next(err);
  }
};

module.exports = {
  createSubscription,
  cancelSubscription,
  getActiveSubscriptions
};
