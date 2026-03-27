const { sendError } = require('../utils/response');

/**
 * Global error handling middleware.
 * Can detect specific Oracle Errors (ORA-*) and map them gracefully.
 */
const errorHandler = (err, req, res, next) => {
  console.error('[Error]:', err);

  let statusCode = err.status || 500;
  let message = err.message || 'Internal Server Error';
  
  // Example Oracle Error Handling mapping
  if (err.errorNum) {
    switch (err.errorNum) {
      case 1400: // ORA-01400: cannot insert NULL
      case 2290: // ORA-02290: check constraint violated
      case 2291: // ORA-02291: integrity constraint violated - parent key not found
      case 2292: // ORA-02292: integrity constraint violated - child record found
      case 1:    // ORA-00001: unique constraint violated
        statusCode = 400; // Bad Request
        message = 'Database constraint violation';
        break;
      // Add more specific custom errors thrown by your PL/SQL procs via RAISE_APPLICATION_ERROR (20000 to 20999)
      default:
        if (err.errorNum >= 20000 && err.errorNum <= 20999) {
          statusCode = 400; // Custom business logic error thrown by PL/SQL
          message = err.message.split('\n')[0]; // Extract the main error message
        } else {
          statusCode = 500;
        }
    }
  }

  sendError(res, message, statusCode, process.env.NODE_ENV === 'development' ? err : undefined);
};

module.exports = errorHandler;
