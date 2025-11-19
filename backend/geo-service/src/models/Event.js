const mongoose = require('mongoose');

const eventSchema = new mongoose.Schema({
  title: {
    type: String,
    required: true,
    trim: true
  },
  description: {
    type: String,
    required: true
  },
  type: {
    type: String,
    enum: ['community_hunt', 'rare_sighting', 'trading_meetup', 'tournament'],
    required: true
  },
  location: {
    type: {
      type: String,
      enum: ['Point'],
      required: true
    },
    coordinates: {
      type: [Number], // [longitude, latitude]
      required: true
    }
  },
  location_name: {
    type: String,
    required: true
  },
  organizer_id: {
    type: String,
    required: true,
    ref: 'User'
  },
  start_time: {
    type: Date,
    required: true
  },
  end_time: {
    type: Date,
    required: true
  },
  max_participants: {
    type: Number,
    default: null
  },
  participants: [{
    user_id: {
      type: String,
      required: true
    },
    joined_at: {
      type: Date,
      default: Date.now
    }
  }],
  pokemon_targets: [{
    pokemon_id: Number,
    pokemon_name: String
  }],
  rarity: {
    type: String,
    enum: ['common', 'uncommon', 'rare', 'legendary'],
    default: 'common'
  },
  is_active: {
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

// Indexes
eventSchema.index({ location: '2dsphere' });
eventSchema.index({ start_time: 1, end_time: 1 });
eventSchema.index({ type: 1, is_active: 1 });

module.exports = mongoose.model('Event', eventSchema);