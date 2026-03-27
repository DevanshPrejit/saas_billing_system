const oracledb = require('oracledb');
const dotenv = require('dotenv');
dotenv.config();

// Auto commit for DML
oracledb.autoCommit = true;

const dbConfig = {
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  connectString: process.env.DB_CONNECTION_STRING // e.g., 'localhost:1521/XEPDB1'
};

/**
 * Initialize Oracle DB Connection Pool
 */
async function initialize() {
  try {
    const pool = await oracledb.createPool({
      ...dbConfig,
      poolMin: 2,
      poolMax: 10,
      poolIncrement: 2
    });
    console.log('Oracle DB connection pool started.');
    return pool;
  } catch (err) {
    console.error('Error starting Oracle DB pool:', err.message);
    throw err;
  }
}

/**
 * Close Oracle DB Connection Pool
 */
async function close() {
  try {
    await oracledb.getPool().close(10);
    console.log('Oracle DB connection pool closed.');
  } catch (err) {
    console.error('Error closing Oracle DB pool:', err.message);
  }
}

/**
 * Execute a simple query
 * @param {string} statement - SQL statement
 * @param {Object} binds - Bind parameters
 * @param {Object} opts - Execution options
 */
async function simpleExecute(statement, binds = {}, opts = {}) {
  let conn;
  opts.outFormat = oracledb.OUT_FORMAT_OBJECT;
  
  try {
    conn = await oracledb.getConnection();
    const result = await conn.execute(statement, binds, opts);
    return result;
  } catch (err) {
    throw err;
  } finally {
    if (conn) {
      try {
        await conn.close();
      } catch (err) {
        console.error('Error closing connection:', err);
      }
    }
  }
}

module.exports = {
  initialize,
  close,
  simpleExecute,
  oracledb
};
