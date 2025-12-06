import Router from 'next/router';

export const isAuthenticated = () => {
  if (typeof window === 'undefined') return false;
  try {
    return !!localStorage.getItem('auth_token');
  } catch {
    return false;
  }
};

export const getCurrentUser = () => {
  if (typeof window === 'undefined') return null;
  try {
    const userStr = localStorage.getItem('current_user');
    return userStr ? JSON.parse(userStr) : null;
  } catch {
    return null;
  }
};

export const login = (token, user) => {
  if (typeof window === 'undefined') return;
  try {
    localStorage.setItem('auth_token', token);
    localStorage.setItem('current_user', JSON.stringify(user));
    // Redirigir con SPA sin reload completo
    Router.push('/');
  } catch (err) {
    console.error('Failed to login:', err);
  }
};

export const logout = () => {
  if (typeof window === 'undefined') return;
  try {
    localStorage.removeItem('auth_token');
    localStorage.removeItem('current_user');
    Router.push('/');
  } catch (err) {
    console.error('Logout error:', err);
  }
};

export const getAuthToken = () => {
  if (typeof window === 'undefined') return null;
  try {
    return localStorage.getItem('auth_token');
  } catch {
    return null;
  }
};