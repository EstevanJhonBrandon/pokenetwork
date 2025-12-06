const Post = require('../models/Post');

// Crear post
exports.createPost = async (req, res) => {
  try {
    const user_id = req.user?.id; // <-- viene del token
    if (!user_id) {
      return res.status(401).json({ success: false, error: 'Unauthorized' });
    }

    const { content, image_url, location, location_name, type = 'text', tags = [] } = req.body;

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
      tags: tags.map(t => t.toLowerCase()),
      is_public: true,
      created_at: new Date()
    });

    await post.save();
    
    const populatedPost = await Post.findById(post._id)
      .populate('user_id', 'username avatar_url level reputation');

    return res.status(201).json({
      success: true,
      data: populatedPost
    });

  } catch (error) {
    return res.status(500).json({
      success: false,
      error: error.message
    });
  }
};


// Feed global
exports.getFeed = async (req, res) => {
  try {
    const page = parseInt(req.query.page ?? 1);
    const limit = parseInt(req.query.limit ?? 20);

    const options = {
      page,
      limit,
      sort: { created_at: -1 },
      populate: {
        path: 'user_id',
        select: 'username avatar_url level reputation'
      }
    };

    const posts = await Post.paginate({ is_public: true }, options);

    return res.json({
      success: true,
      data: posts
    });

  } catch (error) {
    return res.status(500).json({
      success: false,
      error: error.message
    });
  }
};


// Posts de un usuario
exports.getUserPosts = async (req, res) => {
  try {
    const { username } = req.params;
    const page = parseInt(req.query.page ?? 1);
    const limit = parseInt(req.query.limit ?? 20);

    // buscar user _id primero
    const user = await User.findOne({ username }).select('_id');
    if (!user) {
      return res.status(404).json({ success: false, error: 'User not found' });
    }

    const posts = await Post.paginate({ user_id: user._id }, {
      page,
      limit,
      sort: { created_at: -1 }
    });

    return res.json({
      success: true,
      data: posts
    });

  } catch (error) {
    return res.status(500).json({
      success: false,
      error: error.message
    });
  }
};


// Like seguro (sin duplicar)
exports.likePost = async (req, res) => {
  try {
    const user_id = req.user?.id;
    if (!user_id) return res.status(401).json({ success: false, error: 'Unauthorized' });

    const { post_id } = req.params;

    // Ver si ya dio like → evita spam
    const alreadyLiked = await Like.findOne({ post_id, user_id });
    if (alreadyLiked) {
      return res.status(400).json({ success: false, error: 'Already liked' });
    }

    await Like.create({ post_id, user_id });

    const post = await Post.findByIdAndUpdate(
      post_id,
      { $inc: { likes_count: 1 } },
      { new: true }
    );

    return res.json({ success: true, data: post });

  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};


// Comentarios — mínimo
exports.addComment = async (req, res) => {
  try {
    const user_id = req.user?.id;
    if (!user_id) return res.status(401).json({ success: false, error: 'Unauthorized' });

    const { post_id } = req.params;
    const { content } = req.body;

    if (!content) {
      return res.status(400).json({ success: false, error: 'Empty comment' });
    }

    // Creamos el doc comentario
    await Comment.create({
      post_id,
      user_id,
      content,
      created_at: new Date()
    });

    // incrementa contador
    await Post.findByIdAndUpdate(post_id, { $inc: { comments_count: 1 } });

    return res.json({
      success: true,
      message: 'Comment added'
    });

  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};
