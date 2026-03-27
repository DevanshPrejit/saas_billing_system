const { simpleExecute, oracledb } = require('../config/database');

/**
 * Creates a new user by calling proc_create_user
 * @param {Object} userData
 */
const createUser = async ({ p_name, p_email, p_password_hash }) => {
  const statement = `
    BEGIN
      proc_create_user(
        p_name => :p_name,
        p_email => :p_email,
        p_password_hash => :p_password_hash,
        p_user_id => :p_user_id
      );
    END;
  `;

  const binds = {
    p_name,
    p_email,
    p_password_hash,
    p_user_id: { dir: oracledb.BIND_OUT, type: oracledb.NUMBER }
  };

  const result = await simpleExecute(statement, binds);
  return result.outBinds.p_user_id;
};

/**
 * Updates a user's status by calling proc_update_user_status
 * @param {number} userId 
 * @param {string} status 
 */
const updateUserStatus = async (userId, status) => {
  const statement = `
    BEGIN
      proc_update_user_status(
        p_user_id => :p_user_id,
        p_status => :p_status
      );
    END;
  `;

  const binds = {
    p_user_id: userId,
    p_status: status
  };

  await simpleExecute(statement, binds);
  return { userId, status };
};

module.exports = {
  createUser,
  updateUserStatus
};
