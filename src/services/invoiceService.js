const { simpleExecute, oracledb } = require('../config/database');

/**
 * Generates an invoice for a specific subscription by calling proc_generate_invoice
 * @param {Object} invoiceData
 */
const generateInvoice = async ({ p_subscription_id }) => {
  const statement = `
    BEGIN
      proc_generate_invoice(
        p_subscription_id => :p_subscription_id,
        p_invoice_id => :p_invoice_id
      );
    END;
  `;

  const binds = {
    p_subscription_id,
    p_invoice_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
  };

  const result = await simpleExecute(statement, binds);
  return result.outBinds.p_invoice_id;
};

/**
 * Retrieves pending invoices from vw_pending_invoices
 */
const getPendingInvoices = async () => {
  const statement = `SELECT * FROM vw_pending_invoices`;
  const result = await simpleExecute(statement, {});
  return result.rows;
};

module.exports = {
  generateInvoice,
  getPendingInvoices
};
