const express = require('express');
const router = express.Router();

// placeholder
router.get('/messages', (req, res) => {
  res.json({ message: 'Chat endpoints coming soon' });
});

module.exports = router;
