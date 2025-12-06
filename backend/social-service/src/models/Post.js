const mongoose = require('mongoose');
const mongoosePaginate = require('mongoose-paginate-v2');

const postSchema = new mongoose.Schema({
  user_id: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  content: {
    type: String,
    required: true,
    maxlength: 2000
  },
  image_url: String,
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
  location_name: String,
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
  }
}, {
  timestamps: true
});

postSchema.plugin(mongoosePaginate);

postSchema.index({ user_id: 1, created_at: -1 });
postSchema.index({ created_at: -1 });
postSchema.index({ location: '2dsphere' });
postSchema.index({ tags: 1 });

module.exports = mongoose.model('Post', postSchema);