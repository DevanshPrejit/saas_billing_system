const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');

// POST /users
router.post('/', userController.createUser);

// PATCH /users/:id/status
router.patch('/:id/status', userController.updateUserStatus);

module.exports = router;
