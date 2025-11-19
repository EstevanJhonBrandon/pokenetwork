const mongoose = require('mongoose');
const mongoosePaginate = require('mongoose-paginate-v2');

const postSchema = new mongoose.Schema({
  user_id: {
    type: String,
    required: true,
    ref: 'User'
  },
  content: {
    type: String,
    required: true,
    maxlength: 2000
  },
  image_url: {
    type: String,
    default: null
  },
  location: {
    type: {
      type: String,
      enum: ['Point'],
      default: 'Point'
    },
    coordinates: {
      type: [Number],
      default: null
    }
  },
  location_name: {
    type: String,
    default: null
  },
  type: {
    type: String,
    enum: ['text', 'image', 'event', 'achievement'],
    default: 'text'
  },
  likes_count: {
    type: Number,
    default: 0
  },
  comments_count: {
    type: Number,
    default: 0
  },
  shares_count: {
    type: Number,
    default: 0
  },
  tags: [{
    type: String,
    lowercase: true
  }],
  is_public: {
    type: Boolean,
    default: true
  },
  created_at: {
    type: Date,
    default: Date.now
  },
  updated_at: {
    type: Date,
    default: Date.now
  }
}, {
  timestamps: { createdAt: 'created_at', updatedAt: 'updated_at' }
});

// Plugins
postSchema.plugin(mongoosePaginate);

// Indexes
postSchema.index({ user_id: 1, created_at: -1 });
postSchema.index({ created_at: -1 });
postSchema.index({ location: '2dsphere' });
postSchema.index({ tags: 1 });

module.exports = mongoose.model('Post', postSchema);