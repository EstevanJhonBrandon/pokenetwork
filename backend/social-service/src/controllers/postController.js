const Post = require('../models/Post');
const User = require('../models/User');

exports.createPost = async (req, res) => {
  try {
    const { user_id, content, image_url, location, location_name, type = 'text', tags = [] } = req.body;

    const post = new Post({
      user_id,
      content,
      image_url,
      location: location ? {
        type: 'Point',
        coordinates: location.coordinates || [location.lng, location.lat]
      } : null,
      location_name,
      type,
      tags: tags.map(tag => tag.toLowerCase())
    });

    await post.save();
    
    // Populate user data for response
    const populatedPost = await Post.findById(post._id);
    
    res.status(201).json({
      success: true,
      data: populatedPost
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.getFeed = async (req, res) => {
  try {
    const { page = 1, limit = 20, user_id } = req.query;
    
    const options = {
      page: parseInt(page),
      limit: parseInt(limit),
      sort: { created_at: -1 },
      populate: {
        path: 'user_id',
        select: 'username avatar_url level reputation'
      }
    };

    const posts = await Post.paginate({ is_public: true }, options);
    
    res.json({
      success: true,
      data: posts
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.getUserPosts = async (req, res) => {
  try {
    const { user_id } = req.params;
    const { page = 1, limit = 20 } = req.query;
    
    const options = {
      page: parseInt(page),
      limit: parseInt(limit),
      sort: { created_at: -1 }
    };

    const posts = await Post.paginate({ user_id }, options);
    
    res.json({
      success: true,
      data: posts
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.likePost = async (req, res) => {
  try {
    const { post_id } = req.params;
    
    const post = await Post.findByIdAndUpdate(
      post_id,
      { $inc: { likes_count: 1 } },
      { new: true }
    );
    
    if (!post) {
      return res.status(404).json({
        success: false,
        error: 'Post not found'
      });
    }
    
    res.json({
      success: true,
      data: post
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.addComment = async (req, res) => {
  try {
    const { post_id } = req.params;
    const { user_id, content } = req.body;
    
    const post = await Post.findByIdAndUpdate(
      post_id,
      { $inc: { comments_count: 1 } },
      { new: true }
    );
    
    if (!post) {
      return res.status(404).json({
        success: false,
        error: 'Post not found'
      });
    }
    
    // En una implementación real, crearías un documento de comentario separado
    res.json({
      success: true,
      data: post
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};