const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');

// Get user profile by username
router.get('/:username/profile', userController.getUserProfile);

// Update user profile
router.put('/:user_id/profile', userController.updateUserProfile);

// Search users
router.get('/search', userController.searchUsers);

module.exports = router;