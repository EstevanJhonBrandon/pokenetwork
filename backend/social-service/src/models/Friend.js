const mongoose = require('mongoose');

const friendSchema = new mongoose.Schema({
  user_id: {
    type: String,
    required: true,
    ref: 'User'
  },
  friend_id: {
    type: String,
    required: true,
    ref: 'User'
  },
  status: {
    type: String,
    enum: ['pending', 'accepted', 'blocked'],
    default: 'pending'
  },
  created_at: {
    type: Date,
    default: Date.now
  },
  accepted_at: {
    type: Date,
    default: null
  }
}, {
  timestamps: { createdAt: 'created_at' }
});

// Compound index to ensure unique friendships
friendSchema.index({ user_id: 1, friend_id: 1 }, { unique: true });
friendSchema.index({ friend_id: 1, user_id: 1 });

module.exports = mongoose.model('Friend', friendSchema);