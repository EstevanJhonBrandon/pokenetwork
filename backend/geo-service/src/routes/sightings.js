const express = require('express');
const router = express.Router();
const sightingController = require('../controllers/sightingController');

// Report a sighting
router.post('/', sightingController.reportSighting);

// Get sightings with filters
router.get('/', sightingController.getSightings);

// Verify a sighting
router.post('/:sighting_id/verify', sightingController.verifySighting);

module.exports = router;