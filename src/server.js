require('dotenv').config();
const app = require('./app');
const database = require('./config/database');

const PORT = process.env.PORT || 3000;

async function startServer() {
  try {
    // Initialize Database
    console.log('Initializing database module');
    await database.initialize();

    app.listen(PORT, () => {
      console.log(`Server is listening on port: ${PORT}`);
      console.log(`API documentation available at http://localhost:${PORT}/api-docs`);
    });
  } catch (err) {
    console.error('Failed to start server:', err);
    process.exit(1);
  }
}

startServer();

// Handle graceful shutdown
const shutdown = async () => {
  console.log('Shutting down server...');
  try {
    await database.close();
    process.exit(0);
  } catch (err) {
    console.error('Error during shutdown:', err);
    process.exit(1);
  }
};

process.on('SIGTERM', shutdown);
process.on('SIGINT', shutdown);
