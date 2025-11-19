export const isAuthenticated = () => {
  if (typeof window === 'undefined') return false;
  return !!localStorage.getItem('auth_token');
};

export const getCurrentUser = () => {
  if (typeof window === 'undefined') return null;
  const userStr = localStorage.getItem('current_user');
  return userStr ? JSON.parse(userStr) : null;
};

export const login = (token, user) => {
  localStorage.setItem('auth_token', token);
  localStorage.setItem('current_user', JSON.stringify(user));
};

export const logout = () => {
  localStorage.removeItem('auth_token');
  localStorage.removeItem('current_user');
  window.location.href = '/';
};

export const getAuthToken = () => {
  return localStorage.getItem('auth_token');
};