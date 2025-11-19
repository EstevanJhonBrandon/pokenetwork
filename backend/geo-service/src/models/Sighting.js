const mongoose = require('mongoose');

const sightingSchema = new mongoose.Schema({
  user_id: {
    type: String,
    required: true,
    ref: 'User'
  },
  pokemon_id: {
    type: Number,
    required: true
  },
  pokemon_name: {
    type: String,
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
  rarity: {
    type: String,
    enum: ['common', 'uncommon', 'rare', 'legendary'],
    default: 'common'
  },
  verified: {
    type: Boolean,
    default: false
  },
  verification_count: {
    type: Number,
    default: 0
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

// Geo index for location-based queries
sightingSchema.index({ location: '2dsphere' });
sightingSchema.index({ pokemon_id: 1, created_at: -1 });
sightingSchema.index({ user_id: 1, created_at: -1 });

module.exports = mongoose.model('Sighting', sightingSchema);