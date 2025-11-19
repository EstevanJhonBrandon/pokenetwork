const express = require('express');
const router = express.Router();
const Sighting = require('../models/Sighting');

router.get('/', async (req, res) => {
  try {
    const { pokemon_id, days = 7 } = req.query;
    
    const query = {
      created_at: {
        $gte: new Date(Date.now() - days * 24 * 60 * 60 * 1000)
      }
    };
    
    if (pokemon_id) {
      query.pokemon_id = parseInt(pokemon_id);
    }
    
    const sightings = await Sighting.find(query)
      .select('location pokemon_id rarity created_at')
      .limit(1000); // Limit for performance
    
    // Group by area for heatmap (simplified)
    const heatmapData = sightings.map(sighting => ({
      lat: sighting.location.coordinates[1],
      lng: sighting.location.coordinates[0],
      intensity: sighting.rarity === 'legendary' ? 10 : 
                sighting.rarity === 'rare' ? 5 : 
                sighting.rarity === 'uncommon' ? 2 : 1,
      pokemon_id: sighting.pokemon_id
    }));
    
    res.json({
      success: true,
      data: heatmapData
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});

module.exports = router;