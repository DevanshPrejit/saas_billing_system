const { simpleExecute } = require('../config/database');

/**
 * Retrieves the dashboard summary from vw_dashboard_summary
 */
const getDashboardSummary = async () => {
  const statement = `SELECT * FROM vw_dashboard_summary`;
  const result = await simpleExecute(statement, {});
  return result.rows; 
};

module.exports = {
  getDashboardSummary
};
