const express = require('express');
const router = express.Router();
const userController = require('../controllers/userController');

// Perfil público por username
router.get('/:username/profile', userController.getUserProfile);

// Actualizar mi perfil
router.put('/profile', userController.updateUserProfile);

// Buscar usuarios
router.get('/search', userController.searchUsers);

module.exports = router;