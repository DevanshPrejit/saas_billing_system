const { simpleExecute, oracledb } = require('../config/database');

/**
 * Creates a new subscription by calling proc_create_subscription
 * @param {Object} subscriptionData
 */
const createSubscription = async ({ p_user_id, p_plan_id }) => {
  const statement = `
    BEGIN
      proc_create_subscription(
        p_user_id => :p_user_id,
        p_plan_id => :p_plan_id,
        p_subscription_id => :p_subscription_id
      );
    END;
  `;

  const binds = {
    p_user_id,
    p_plan_id,
    p_subscription_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
  };

  const result = await simpleExecute(statement, binds);
  return result.outBinds.p_subscription_id;
};

/**
 * Cancels a subscription by calling proc_cancel_subscription
 * @param {number} p_subscription_id 
 */
const cancelSubscription = async (p_subscription_id) => {
  const statement = `
    BEGIN
      proc_cancel_subscription(
        p_subscription_id => :p_subscription_id
      );
    END;
  `;

  const binds = {
    p_subscription_id
  };

  await simpleExecute(statement, binds);
  return { subscriptionId: p_subscription_id, status: 'canceled' };
};

/**
 * Retrieves active subscriptions from vw_active_subscriptions
 */
const getActiveSubscriptions = async () => {
  const statement = `SELECT * FROM vw_active_subscriptions`;
  const result = await simpleExecute(statement, {});
  return result.rows;
};

module.exports = {
  createSubscription,
  cancelSubscription,
  getActiveSubscriptions
};
