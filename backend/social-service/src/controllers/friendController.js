const Friend = require('../models/Friend');
const User = require('../models/User');

exports.getFriends = async (req, res) => {
  try {
    const { user_id } = req.params;
    const { status = 'accepted', page = 1, limit = 50 } = req.query;
    
    const friends = await Friend.find({
      $or: [
        { user_id, status },
        { friend_id: user_id, status }
      ]
    })
    .populate('user_id', 'username avatar_url level reputation')
    .populate('friend_id', 'username avatar_url level reputation')
    .limit(limit * 1)
    .skip((page - 1) * limit)
    .sort({ created_at: -1 });
    
    // Format response to always show friend's profile
    const formattedFriends = friends.map(friend => {
      const friendProfile = friend.user_id._id.toString() === user_id ? 
        friend.friend_id : friend.user_id;
      
      return {
        friendship_id: friend._id,
        status: friend.status,
        created_at: friend.created_at,
        friend: friendProfile
      };
    });
    
    res.json({
      success: true,
      data: formattedFriends
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.addFriend = async (req, res) => {
  try {
    const { user_id } = req.params;
    const { friend_id } = req.body;
    
    if (user_id === friend_id) {
      return res.status(400).json({
        success: false,
        error: 'Cannot add yourself as a friend'
      });
    }
    
    // Check if friendship already exists
    const existingFriendship = await Friend.findOne({
      $or: [
        { user_id, friend_id },
        { user_id: friend_id, friend_id: user_id }
      ]
    });
    
    if (existingFriendship) {
      return res.status(400).json({
        success: false,
        error: 'Friendship already exists'
      });
    }
    
    const friendship = new Friend({
      user_id,
      friend_id,
      status: 'pending'
    });
    
    await friendship.save();
    
    res.status(201).json({
      success: true,
      data: friendship
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.acceptFriendRequest = async (req, res) => {
  try {
    const { user_id } = req.params;
    const { friendship_id } = req.body;
    
    const friendship = await Friend.findOne({
      _id: friendship_id,
      friend_id: user_id,
      status: 'pending'
    });
    
    if (!friendship) {
      return res.status(404).json({
        success: false,
        error: 'Friend request not found'
      });
    }
    
    friendship.status = 'accepted';
    friendship.accepted_at = new Date();
    await friendship.save();
    
    // Update friends count for both users
    await User.findByIdAndUpdate(friendship.user_id, { $inc: { friends_count: 1 } });
    await User.findByIdAndUpdate(friendship.friend_id, { $inc: { friends_count: 1 } });
    
    res.json({
      success: true,
      data: friendship
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.removeFriend = async (req, res) => {
  try {
    const { user_id, friend_id } = req.params;
    
    const friendship = await Friend.findOneAndDelete({
      $or: [
        { user_id, friend_id },
        { user_id: friend_id, friend_id: user_id }
      ]
    });
    
    if (!friendship) {
      return res.status(404).json({
        success: false,
        error: 'Friendship not found'
      });
    }
    
    // Update friends count for both users
    if (friendship.status === 'accepted') {
      await User.findByIdAndUpdate(friendship.user_id, { $inc: { friends_count: -1 } });
      await User.findByIdAndUpdate(friendship.friend_id, { $inc: { friends_count: -1 } });
    }
    
    res.json({
      success: true,
      message: 'Friend removed successfully'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};