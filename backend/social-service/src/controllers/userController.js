const User = require('../models/User');

// Perfil público por username
exports.getUserProfile = async (req, res) => {
  try {
    const { username } = req.params;
    
    const user = await User.findOne({ username })
      .select('username avatar_url level reputation pokemon_count bio badges');

    if (!user) {
      return res.status(404).json({ success: false, error: 'User not found' });
    }

    return res.json({ success: true, data: user });

  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};


// Update perfil del usuario logueado
exports.updateUserProfile = async (req, res) => {
  try {
    const user_id = req.user?.id;
    if (!user_id) return res.status(401).json({ success: false, error: 'Unauthorized' });

    // limit what can be updated
    const allowedFields = ['avatar_url', 'bio', 'location', 'badges'];
    const updateData = {};

    allowedFields.forEach(field => {
      if (req.body[field] !== undefined) {
        updateData[field] = req.body[field];
      }
    });

    updateData.updated_at = new Date();

    const user = await User.findByIdAndUpdate(user_id, updateData, {
      new: true,
      runValidators: true
    });

    return res.json({ success: true, data: user });

  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};


// Search usuarios
exports.searchUsers = async (req, res) => {
  try {
    const q = req.query.query;
    const page = parseInt(req.query.page ?? 1);
    const limit = parseInt(req.query.limit ?? 20);

    if (!q || q.length < 2) {
      return res.status(400).json({ success: false, error: 'Query too short' });
    }

    const searchRegex = new RegExp(q, 'i');

    const users = await User.find({
      $or: [{ username: searchRegex }, { email: searchRegex }]
    })
      .select('username avatar_url level reputation pokemon_count')
      .limit(limit)
      .skip((page - 1) * limit)
      .sort({ reputation: -1 });

    return res.json({ success: true, data: users });

  } catch (error) {
    return res.status(500).json({ success: false, error: error.message });
  }
};
