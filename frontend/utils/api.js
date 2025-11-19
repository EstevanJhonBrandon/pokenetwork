import axios from 'axios';

const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000';

const api = axios.create({
  baseURL: API_BASE_URL,
  timeout: 10000,
});

// Interceptor para agregar token de autenticación
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('auth_token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

// Funciones de API
export const socialAPI = {
  getFeed: (page = 1) => api.get(`/social/feed?page=${page}`),
  createPost: (data) => api.post('/social/posts', data),
  likePost: (postId) => api.post(`/social/posts/${postId}/like`),
  getFriends: () => api.get('/social/friends'),
  addFriend: (userId) => api.post('/social/friends', { friend_id: userId }),
};

export const tradingAPI = {
  getMarketplace: (filters = {}) => api.get('/trading/marketplace', { params: filters }),
  createTrade: (data) => api.post('/trading/trades', data),
  getMyTrades: () => api.get('/trading/my-trades'),
  acceptTrade: (tradeId) => api.post(`/trading/trades/${tradeId}/accept`),
};

export const geoAPI = {
  getNearby: (lat, lng, radius = 5) => 
    api.get(`/geo/nearby?lat=${lat}&lng=${lng}&radius=${radius}`),
  reportSighting: (data) => api.post('/geo/sightings', data),
  getEvents: () => api.get('/geo/events'),
};

export const authAPI = {
  login: (credentials) => api.post('/auth/login', credentials),
  register: (userData) => api.post('/auth/register', userData),
  getProfile: () => api.get('/auth/profile'),
};

export default api;