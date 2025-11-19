const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const mongoose = require('mongoose');

const app = express();

// Routes
const sightingsRoutes = require('./routes/sightings');
const eventsRoutes = require('./routes/events');
const heatmapRoutes = require('./routes/heatmap');

// Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());

// Routes
app.use('/sightings', sightingsRoutes);
app.use('/events', eventsRoutes);
app.use('/heatmap', heatmapRoutes);

// Health check
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    service: 'geo-service',
    timestamp: new Date().toISOString()
  });
});

// Admin routes
app.get('/admin/stats', async (req, res) => {
  try {
    const Sighting = require('./models/Sighting');
    const Event = require('./models/Event');
    
    const totalSightings = await Sighting.countDocuments();
    const totalEvents = await Event.countDocuments();
    const sightingsToday = await Sighting.countDocuments({ 
      created_at: { $gte: new Date(Date.now() - 24 * 60 * 60 * 1000) } 
    });
    
    res.json({
      total_sightings: totalSightings,
      total_events: totalEvents,
      sightings_today: sightingsToday,
      active_events: await Event.countDocuments({ 
        end_time: { $gte: new Date() } 
      })
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Nearby endpoint
app.get('/nearby', async (req, res) => {
  try {
    const { lat, lng, radius = 5.0 } = req.query;
    
    if (!lat || !lng) {
      return res.status(400).json({
        success: false,
        error: 'Latitude and longitude are required'
      });
    }
    
    const Sighting = require('./models/Sighting');
    const Event = require('./models/Event');
    
    // Convert radius to radians (approximate)
    const radiusRad = radius / 111.32; // 1 degree ≈ 111.32 km
    
    // Find nearby sightings (last 24 hours)
    const nearbySightings = await Sighting.find({
      location: {
        $geoWithin: {
          $centerSphere: [[parseFloat(lng), parseFloat(lat)], radiusRad]
        }
      },
      created_at: { $gte: new Date(Date.now() - 24 * 60 * 60 * 1000) }
    }).populate('user_id', 'username').limit(50);
    
    // Find nearby events
    const nearbyEvents = await Event.find({
      location: {
        $geoWithin: {
          $centerSphere: [[parseFloat(lng), parseFloat(lat)], radiusRad]
        }
      },
      end_time: { $gte: new Date() }
    }).limit(20);
    
    res.json({
      success: true,
      data: {
        sightings: nearbySightings,
        events: nearbyEvents,
        user_location: { lat: parseFloat(lat), lng: parseFloat(lng) }
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});

// Database connection
mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/pokenetwork_geo')
  .then(() => console.log('Connected to MongoDB'))
  .catch(err => console.error('MongoDB connection error:', err));

const PORT = process.env.PORT || 8003;
app.listen(PORT, () => {
  console.log(`Geo service running on port ${PORT}`);
});

module.exports = app;