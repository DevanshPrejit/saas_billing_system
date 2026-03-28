const ordsClient = require('../config/ordsClient');

const createUser = async ({ p_name, p_email, p_password_hash }) => {
  // Matches our ORDS definition for POST /users
  const payload = {
    name: p_name,
    email: p_email,
    password: p_password_hash
  };

  const response = await ordsClient.post('/users', payload);
  return response.data.userId;
};

const updateUserStatus = async (userId, status) => {
  // Matches our ORDS definition for PUT (PATCH) /users/:id/status
  const payload = {
    status
  };

  await ordsClient.put(`/users/${userId}/status`, payload);
  return { userId, status };
};

module.exports = {
  createUser,
  updateUserStatus
};
