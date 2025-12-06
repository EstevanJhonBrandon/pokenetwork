const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const mongoose = require('mongoose');
const { createServer } = require('http');
const { Server } = require('socket.io');

const app = express();
const server = createServer(app);

const allowed = (process.env.ALLOWED_ORIGINS || "http://localhost:3000").split(",")

app.use(cors({
  origin: allowed,
  credentials: true
}))

const io = new Server(server, {
  cors: {
    origin: allowed,
    methods: ["GET", "POST"],
    credentials: true
  }
})

// Routes
const postRoutes = require('./routes/posts');
const userRoutes = require('./routes/users');
const friendRoutes = require('./routes/friends');
const chatRoutes = require('./routes/chat');

// Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());

// Routes
app.use('/posts', postRoutes);
app.use('/users', userRoutes);
app.use('/friends', friendRoutes);
app.use('/chat', chatRoutes);

// Health check
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    service: 'social-service',
    timestamp: new Date().toISOString()
  });
});

// Admin routes
app.get('/admin/stats', async (req, res) => {
  if (!req.headers.authorization) {
    return res.status(403).json({ error: 'Forbidden' })
  }
  try {
    const Post = require('./models/Post');
    const User = require('./models/User');
    
    const totalPosts = await Post.countDocuments();
    const totalUsers = await User.countDocuments();
    const activeUsers = await User.countDocuments({ last_active: { $gte: new Date(Date.now() - 24 * 60 * 60 * 1000) } });
    
    res.json({
      total_posts: totalPosts,
      total_users: totalUsers,
      active_users: activeUsers,
      posts_today: await Post.countDocuments({ 
        created_at: { $gte: new Date(Date.now() - 24 * 60 * 60 * 1000) } 
      })
    });
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Socket.io for real-time features
io.on('connection', (socket) => {
  console.log('User connected:', socket.id);
  
  socket.on('join_user', (userId) => {
    socket.join(`user_${userId}`);
  });
  
  socket.on('new_post', (post) => {
    socket.broadcast.emit('new_post', post);
  });
  
  socket.on('new_message', (message) => {
    const { recipient_id } = message;
    socket.to(`user_${recipient_id}`).emit('new_message', message);
  });
  
  socket.on('disconnect', () => {
    console.log('User disconnected:', socket.id);
  });
});

// Database connection
mongoose.connect(process.env.MONGODB_URI || 'mongodb://mongo:27017/pokenetwork_social')
  .then(() => console.log('Connected to MongoDB'))
  .catch(err => console.error('MongoDB connection error:', err));

const PORT = process.env.PORT || 8001;
server.listen(PORT, () => {
  console.log(`Social service running on port ${PORT}`);
});

module.exports = app;