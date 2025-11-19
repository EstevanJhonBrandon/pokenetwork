const express = require('express');
const router = express.Router();
const postController = require('../controllers/postController');

// Create a new post
router.post('/', postController.createPost);

// Get social feed
router.get('/feed', postController.getFeed);

// Get user's posts
router.get('/user/:user_id', postController.getUserPosts);

// Like a post
router.post('/:post_id/like', postController.likePost);

// Add comment to post
router.post('/:post_id/comment', postController.addComment);

module.exports = router;