const express = require('express');
const router = express.Router();
const eventController = require('../controllers/eventController');

// Create an event
router.post('/', eventController.createEvent);

// Get events
router.get('/', eventController.getEvents);

// Join an event
router.post('/:event_id/join', eventController.joinEvent);

module.exports = router;