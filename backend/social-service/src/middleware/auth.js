const jwt = require('jsonwebtoken');

const authenticate = (req, res, next) => {
  // primero revisa si el gateway ya puso datos
  const userId = req.header('X-User-Id');
  if (userId) {
    req.user = { id: userId };
    return next();
  }

  // fallback: JWT local
  const token = req.header('Authorization')?.replace('Bearer ', '');

  if (!token) {
    return res.status(401).json({ error: 'No token' });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(400).json({ error: 'Invalid token' });
  }
};

module.exports = authenticate;