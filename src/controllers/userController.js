const userService = require('../services/userService');
const { sendSuccess } = require('../utils/response');

const createUser = async (req, res, next) => {
  try {
    const { name, email, password } = req.body;
    // Basic validation
    if (!name || !email || !password) {
      const error = new Error('Name, email, and password are required');
      error.status = 400;
      throw error;
    }

    const userId = await userService.createUser({
      p_name: name,
      p_email: email,
      p_password_hash: password // In real world this should be hashed first
    });

    sendSuccess(res, { userId, name, email }, 'User created successfully', 201);
  } catch (err) {
    next(err);
  }
};

const updateUserStatus = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    if (!status) {
      const error = new Error('Status is required');
      error.status = 400;
      throw error;
    }

    const result = await userService.updateUserStatus(id, status);
    sendSuccess(res, result, 'User status updated successfully');
  } catch (err) {
    next(err);
  }
};

module.exports = {
  createUser,
  updateUserStatus
};
