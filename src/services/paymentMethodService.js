const { simpleExecute, oracledb } = require('../config/database');

/**
 * Adds a new payment method by calling proc_add_payment_method
 * @param {Object} paymentMethodData
 */
const addPaymentMethod = async ({ p_user_id, p_card_type, p_last_four, p_expiry_date, p_stripe_token }) => {
  const statement = `
    BEGIN
      proc_add_payment_method(
        p_user_id => :p_user_id,
        p_card_type => :p_card_type,
        p_last_four => :p_last_four,
        p_expiry_date => TO_DATE(:p_expiry_date, 'YYYY-MM'),
        p_stripe_token => :p_stripe_token,
        p_payment_method_id => :p_payment_method_id
      );
    END;
  `;

  const binds = {
    p_user_id,
    p_card_type,
    p_last_four,
    p_expiry_date, // Expects 'YYYY-MM' from frontend
    p_stripe_token,
    p_payment_method_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
  };

  const result = await simpleExecute(statement, binds);
  return result.outBinds.p_payment_method_id;
};

module.exports = {
  addPaymentMethod
};
