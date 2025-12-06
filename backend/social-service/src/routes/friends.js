const express = require('express');
const router = express.Router();
const friendController = require('../controllers/friendController');

// Siempre usa el user del token (req.user)
// El Gateway mete req.user automáticamente

// Listar mis amigos
router.get('/', friendController.getFriends);

// Enviar solicitud de amistad
router.post('/', friendController.addFriend);

// Aceptar solicitud (por ID de friendship)
router.post('/:friendship_id/accept', friendController.acceptFriend);

// Eliminar amigo
router.delete('/:friend_id', friendController.removeFriend);

module.exports = router;
