const Friend = require('../models/Friend');
const User = require('../models/User');

// Listar amigos
exports.getFriends = async (req, res) => {
  try {
    const user_id = req.user?.id;
    if (!user_id) return res.status(401).json({ success: false, error: 'Unauthorized' });

    const page = parseInt(req.query.page ?? 1);
    const limit = parseInt(req.query.limit ?? 20);

    const friends = await Friend.find({
      $or: [
        { user_id, status: 'accepted' },
        { friend_id: user_id, status: 'accepted' }
      ]
    })
      .populate('user_id', 'username avatar_url level reputation')
      .populate('friend_id', 'username avatar_url level reputation')
      .limit(limit)
      .skip((page - 1) * limit)
      .sort({ created_at: -1 });

    // Map to always return "the other person"
    const result = friends.map(f => {
      const selfIsUserId = f.user_id._id.toString() === user_id;
      const friendProfile = selfIsUserId ? f.friend_id : f.user_id;
      return {
        ...friendProfile.toObject(),
        friendship: {
          id: f._id,
          status: f.status,
          created_at: f.created_at
        }
      };
    });

    return res.json({ success: true, data: result });

  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};


// Agregar amigo
exports.addFriend = async (req, res) => {
  try {
    const user_id = req.user?.id;
    if (!user_id) return res.status(401).json({ success: false, error: 'Unauthorized' });

    const { friend_id } = req.body;

    if (!friend_id) {
      return res.status(400).json({ success: false, error: 'friend_id missing' });
    }

    if (user_id === friend_id) {
      return res.status(400).json({ success: false, error: 'Cannot add yourself' });
    }

    const existing = await Friend.findOne({
      $or: [
        { user_id, friend_id },
        { user_id: friend_id, friend_id: user_id }
      ]
    });

    if (existing) {
      return res.status(400).json({ success: false, error: 'Friendship already exists' });
    }

    const friendship = await Friend.create({
      user_id,
      friend_id,
      status: 'pending',
      created_at: new Date()
    });

    return res.status(201).json({ success: true, data: friendship });

  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};


// Aceptar amigo
exports.acceptFriend = async (req, res) => {
  try {
    const user_id = req.user?.id;
    if (!user_id) return res.status(401).json({ success: false, error: 'Unauthorized' });

    const { friendship_id } = req.params;

    const friendship = await Friend.findOneAndUpdate(
      { _id: friendship_id, friend_id: user_id, status: 'pending' }, 
      { status: 'accepted', accepted_at: new Date() },
      { new: true }
    );

    if (!friendship) {
      return res.status(404).json({ success: false, error: 'Not found' });
    }

    // increase counters
    await User.findByIdAndUpdate(friendship.user_id, { $inc: { friends_count: 1 } });
    await User.findByIdAndUpdate(friendship.friend_id, { $inc: { friends_count: 1 } });

    return res.json({ success: true, data: friendship });

  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};
