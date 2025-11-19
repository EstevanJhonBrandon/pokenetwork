const Event = require('../models/Event');

exports.createEvent = async (req, res) => {
  try {
    const {
      title,
      description,
      type,
      lat,
      lng,
      location_name,
      organizer_id,
      start_time,
      end_time,
      max_participants,
      pokemon_targets,
      rarity
    } = req.body;

    const event = new Event({
      title,
      description,
      type,
      location: {
        type: 'Point',
        coordinates: [parseFloat(lng), parseFloat(lat)]
      },
      location_name,
      organizer_id,
      start_time: new Date(start_time),
      end_time: new Date(end_time),
      max_participants,
      pokemon_targets,
      rarity
    });

    await event.save();
    
    res.status(201).json({
      success: true,
      data: event
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.getEvents = async (req, res) => {
  try {
    const { type, active = true, page = 1, limit = 20 } = req.query;
    
    const query = {};
    
    if (type) {
      query.type = type;
    }
    
    if (active) {
      query.end_time = { $gte: new Date() };
      query.is_active = true;
    }
    
    const events = await Event.find(query)
      .populate('organizer_id', 'username')
      .limit(limit * 1)
      .skip((page - 1) * limit)
      .sort({ start_time: 1 });
    
    res.json({
      success: true,
      data: events
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};

exports.joinEvent = async (req, res) => {
  try {
    const { event_id } = req.params;
    const { user_id } = req.body;
    
    const event = await Event.findById(event_id);
    
    if (!event) {
      return res.status(404).json({
        success: false,
        error: 'Event not found'
      });
    }
    
    // Check if event is full
    if (event.max_participants && event.participants.length >= event.max_participants) {
      return res.status(400).json({
        success: false,
        error: 'Event is full'
      });
    }
    
    // Check if user already joined
    const alreadyJoined = event.participants.some(p => p.user_id === user_id);
    if (alreadyJoined) {
      return res.status(400).json({
        success: false,
        error: 'Already joined this event'
      });
    }
    
    event.participants.push({
      user_id,
      joined_at: new Date()
    });
    
    await event.save();
    
    res.json({
      success: true,
      data: event
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
};