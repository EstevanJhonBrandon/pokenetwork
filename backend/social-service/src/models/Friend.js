const mongoose = require('mongoose');

const friendSchema = new mongoose.Schema({
  user_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  friend_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  status: {
    type: String,
    enum: ['pending', 'accepted', 'blocked'],
    default: 'pending'
  },
  accepted_at: {
    type: Date,
    default: null
  }
}, {
  timestamps: { createdAt: 'created_at' }
});

// Unique friendship
friendSchema.index({ user_id: 1, friend_id: 1 }, { unique: true });
friendSchema.index({ friend_id: 1, user_id: 1 });

module.exports = mongoose.model('Friend', friendSchema);
