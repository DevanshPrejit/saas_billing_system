const { simpleExecute, oracledb } = require('../config/database');

/**
 * Processes a payment by calling proc_process_payment
 * @param {Object} paymentData
 */
const processPayment = async ({ p_invoice_id, p_payment_method_id, p_amount }) => {
  const statement = `
    BEGIN
      proc_process_payment(
        p_invoice_id => :p_invoice_id,
        p_payment_method_id => :p_payment_method_id,
        p_amount => :p_amount,
        p_payment_id => :p_payment_id
      );
    END;
  `;

  const binds = {
    p_invoice_id,
    p_payment_method_id,
    p_amount,
    p_payment_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
  };

  const result = await simpleExecute(statement, binds);
  return result.outBinds.p_payment_id;
};

module.exports = {
  processPayment
};
