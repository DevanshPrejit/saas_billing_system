/**
 * Standard API response formatter
 */
const sendSuccess = (res, data = {}, message = 'Operation successful', statusCode = 200) => {
  return res.status(statusCode).json({
    success: true,
    message,
    data
  });
};

const sendError = (res, errorMsg = 'Internal Server Error', statusCode = 500, errorDetails = null) => {
  return res.status(statusCode).json({
    success: false,
    message: errorMsg,
    error: errorDetails
  });
};

module.exports = {
  sendSuccess,
  sendError
};
