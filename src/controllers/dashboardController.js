const dashboardService = require('../services/dashboardService');
const { sendSuccess } = require('../utils/response');

const getDashboardSummary = async (req, res, next) => {
  try {
    const summaryRows = await dashboardService.getDashboardSummary();
    const summary = summaryRows.length > 0 ? summaryRows[0] : {};
    sendSuccess(res, summary, 'Dashboard summary fetched successfully');
  } catch (err) {
    next(err);
  }
};

module.exports = {
  getDashboardSummary
};
