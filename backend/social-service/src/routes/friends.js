const express = require('express');
const router = express.Router();
const friendController = require('../controllers/friendController');

// Get user's friends
router.get('/:user_id/friends', friendController.getFriends);

// Add friend
router.post('/:user_id/friends', friendController.addFriend);

// Accept friend request
router.post('/:user_id/friends/accept', friendController.acceptFriendRequest);

// Remove friend
router.delete('/:user_id/friends/:friend_id', friendController.removeFriend);

module.exports = router;