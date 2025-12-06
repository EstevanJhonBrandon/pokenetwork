// utils/api.js
import axios from 'axios';

const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8003';

const api = axios.create({
  baseURL: API_BASE_URL,
  timeout: 10000,
});

// Interceptor: auth token
api.interceptors.request.use(
  (config) => {
    if (typeof window !== 'undefined') {
      const token = localStorage.getItem('auth_token');
      if (token) {
        config.headers.Authorization = `Bearer ${token}`;
      }
    }
    return config;
  },
  (error) => Promise.reject(error)
);

export const geoAPI = {
  getEvents: ({ type, active, page = 1, limit = 20 } = {}) =>
    api.get(`/events`, {
      params: {
        type: type !== 'all' ? type : undefined,
        active: active !== 'all' ? active : undefined,
        page,
        limit
      }
    }),

  joinEvent: (eventId, userId) =>
    api.post(`/events/${eventId}/join`, { user_id: userId }),

  getHeatmap: (pokemon_id, days = 7) =>
    api.get(`/heatmap`, {
      params: { pokemon_id, days },
    }),

  getNearby: (lat, lng, radius = 5) =>
    api.get(`/nearby`, {
      params: { lat, lng, radius }
    }),
};

export default api;
