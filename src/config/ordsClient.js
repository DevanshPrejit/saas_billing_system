const axios = require('axios');
require('dotenv').config();

const ordsClient = axios.create({
  baseURL: process.env.ORDS_BASE_URL,
  headers: {
    'Content-Type': 'application/json'
  }
});

// Add an interceptor to cleanly format ORDS errors
ordsClient.interceptors.response.use(
  response => response,
  error => {
    console.error('ORDS API Error:', error.message);
    if (error.response) {
      console.error('ORDS API Response data:', error.response.data);
      // Try to pass up a cleaner error
      const customError = new Error(error.response.data.message || 'Error occurred communicating with Oracle DB ORDS');
      customError.status = error.response.status;
      throw customError;
    }
    throw error;
  }
);

module.exports = ordsClient;
