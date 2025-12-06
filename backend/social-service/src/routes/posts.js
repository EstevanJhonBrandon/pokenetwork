const express = require('express');
const router = express.Router();
const postController = require('../controllers/postController');

// Crear post
router.post('/', postController.createPost);

// Feed global
router.get('/feed', postController.getFeed);

// Posts por usuario (por username)
router.get('/user/:username', postController.getUserPosts);

// Like a post
router.post('/:post_id/like', postController.likePost);

// Add comment
router.post('/:post_id/comment', postController.addComment);

module.exports = router;
