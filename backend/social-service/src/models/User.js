const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  username: {
    type: String,
    required: true,
    unique: true,
    trim: true,
    minlength: 3,
    maxlength: 50
  },
  email: {
    type: String,
    required: true,
    unique: true,
    trim: true,
    lowercase: true
  },
  avatar_url: String,
  bio: {
    type: String,
    maxlength: 500,
    default: ''
  },
  level: {
    type: Number,
    default: 1
  },
  reputation: {
    type: Number,
    default: 0
  },
  pokemon_count: {
    type: Number,
    default: 0
  },
  trades_completed: {
    type: Number,
    default: 0
  },
  friends_count: {
    type: Number,
    default: 0
  },
  team: {
    type: String,
    enum: ['Valor', 'Mystic', 'Instinct', null],
    default: null
  },
  region: {
    type: String,
    default: 'Kanto'
  },
  last_active: {
    type: Date,
    default: Date.now
  }
}, {
  timestamps: true
});

userSchema.index({ username: 1 });
userSchema.index({ email: 1 });
userSchema.index({ reputation: -1 });
userSchema.index({ last_active: -1 });

module.exports = mongoose.model('User', userSchema);
