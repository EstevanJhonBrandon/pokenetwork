const Sighting = require('../models/Sighting');

exports.reportSighting = async (req, res) => {
  try {
    const { user_id, pokemon_id, pokemon_name, lat, lng, rarity = 'common' } = req.body;

    const sighting = new Sighting({
      user_id,
      pokemon_id,
      pokemon_name,
      location: {
        type: 'Point',
        coordinates: [parseFloat(lng), parseFloat(lat)]
      },
      rarity
    });

    await sighting.save();
    
    res.status(201).json({
      success: true,
      data: sighting
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.getSightings = async (req, res) => {
  try {
    const { pokemon_id, user_id, days = 7, page = 1, limit = 50 } = req.query;
    
    const query = {};
    
    if (pokemon_id) {
      query.pokemon_id = parseInt(pokemon_id);
    }
    
    if (user_id) {
      query.user_id = user_id;
    }
    
    // Filter by time
    if (days) {
      query.created_at = {
        $gte: new Date(Date.now() - days * 24 * 60 * 60 * 1000)
      };
    }
    
    const sightings = await Sighting.find(query)
      .populate('user_id', 'username')
      .limit(limit * 1)
      .skip((page - 1) * limit)
      .sort({ created_at: -1 });
    
    res.json({
      success: true,
      data: sightings
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.verifySighting = async (req, res) => {
  try {
    const { sighting_id } = req.params;
    
    const sighting = await Sighting.findByIdAndUpdate(
      sighting_id,
      { 
        $inc: { verification_count: 1 },
        verified: true 
      },
      { new: true }
    );
    
    if (!sighting) {
      return res.status(404).json({
        success: false,
        error: 'Sighting not found'
      });
    }
    
    res.json({
      success: true,
      data: sighting
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};