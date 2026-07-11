const getAuthHeaders = () => {
  const token = localStorage.getItem('token');
  return {
    'Content-Type': 'application/json',
    ...(token ? { 'Authorization': `Bearer ${token}` } : {})
  };
};

const handleResponse = async (response) => {
  if (response.status === 401) {
    // Session expired or unauthorized
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    window.location.href = '/login';
    throw new Error('Session expired. Please log in again.');
  }

  const data = await response.json();
  if (!response.ok) {
    throw new Error(data.detail || 'An error occurred. Please try again.');
  }
  return data;
};

export const api = {
  // Authentication
  async login(email, password) {
    const res = await fetch('/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password })
    });
    const data = await handleResponse(res);
    if (data.access_token) {
      localStorage.setItem('token', data.access_token);
      localStorage.setItem('user', JSON.stringify({
        id: data.user_id,
        name: data.name,
        email: data.email,
        role: data.role || 'operator'
      }));
    }
    return data;
  },

  async register(name, email, password, confirmPassword) {
    const res = await fetch('/auth/register', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        name,
        email,
        password,
        confirm_password: confirmPassword
      })
    });
    const data = await handleResponse(res);
    if (data.access_token) {
      localStorage.setItem('token', data.access_token);
      localStorage.setItem('user', JSON.stringify({
        id: data.user_id,
        name: data.name,
        email: data.email,
        role: data.role || 'operator'
      }));
    }
    return data;
  },

  logout() {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    window.location.href = '/login';
  },

  getCurrentUser() {
    const userJson = localStorage.getItem('user');
    return userJson ? JSON.parse(userJson) : null;
  },

  isAuthenticated() {
    return !!localStorage.getItem('token');
  },

  isAdmin() {
    const user = this.getCurrentUser();
    return user?.role === 'admin';
  },

  // Operator Profile settings update
  async updateProfile(name, currentPassword, newPassword) {
    const payload = {};
    if (name) payload.name = name;
    if (newPassword) {
      payload.current_password = currentPassword;
      payload.new_password = newPassword;
    }

    const res = await fetch('/auth/profile', {
      method: 'PUT',
      headers: getAuthHeaders(),
      body: JSON.stringify(payload)
    });
    const data = await handleResponse(res);
    if (data.status === 'success') {
      const user = this.getCurrentUser();
      if (user) {
        user.name = data.name;
        localStorage.setItem('user', JSON.stringify(user));
      }
    }
    return data;
  },

  // ──────────────────────────────────────
  // Admin: User Management
  // ──────────────────────────────────────
  async listUsers() {
    const res = await fetch('/auth/users', {
      headers: getAuthHeaders()
    });
    return handleResponse(res);
  },

  async createUser(name, email, password, role = 'operator') {
    const res = await fetch('/auth/users', {
      method: 'POST',
      headers: getAuthHeaders(),
      body: JSON.stringify({ name, email, password, role })
    });
    return handleResponse(res);
  },

  async deleteUser(userId) {
    const res = await fetch(`/auth/users/${userId}`, {
      method: 'DELETE',
      headers: getAuthHeaders()
    });
    return handleResponse(res);
  },

  async resetUserPassword(email, newPassword) {
    const res = await fetch('/auth/reset-password', {
      method: 'POST',
      headers: getAuthHeaders(),
      body: JSON.stringify({ email, new_password: newPassword })
    });
    return handleResponse(res);
  },

  // ──────────────────────────────────────
  // Public: Forgot Password
  // ──────────────────────────────────────
  async forgotPassword(email) {
    const res = await fetch('/auth/forgot-password', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email })
    });
    return handleResponse(res);
  },

  // Dashboard Metrics
  async getDashboard() {
    const res = await fetch('/dashboard', {
      headers: getAuthHeaders()
    });
    return handleResponse(res);
  },

  // Scan History
  async getScanHistory({ query, fileType, riskLevel } = {}) {
    const params = new URLSearchParams();
    if (query) params.append('query', query);
    if (fileType) params.append('file_type', fileType);
    if (riskLevel) params.append('risk_level', riskLevel);

    const queryString = params.toString();
    const url = `/scan-history${queryString ? `?${queryString}` : ''}`;

    const res = await fetch(url, {
      headers: getAuthHeaders()
    });
    return handleResponse(res);
  },

  async deleteScan(scanId) {
    const res = await fetch(`/scan-history/${scanId}`, {
      method: 'DELETE',
      headers: getAuthHeaders()
    });
    return handleResponse(res);
  },

  // Threat Report
  async getThreatReport(scanId) {
    const res = await fetch(`/threat-reports/${scanId}`, {
      headers: getAuthHeaders()
    });
    return handleResponse(res);
  },

  // Settings
  async getSettings() {
    const res = await fetch('/settings', {
      headers: getAuthHeaders()
    });
    return handleResponse(res);
  },

  async updateSettings(settingsData) {
    const res = await fetch('/settings', {
      method: 'PUT',
      headers: getAuthHeaders(),
      body: JSON.stringify(settingsData)
    });
    return handleResponse(res);
  },

  // Scan File (Stego AI + VirusTotal)
  async scanFile(file) {
    const formData = new FormData();
    formData.append('file', file);
    
    // Determine path based on file type
    let path = 'document';
    const imageExts = ['png', 'jpg', 'jpeg', 'gif', 'bmp', 'tiff', 'webp', 'heic', 'heif', 'jfif', 'pjpeg', 'pjp'];

    if (file.type) {
      if (file.type.startsWith('image/') || ['image/jpg', 'image/pjpeg', 'image/pjp'].includes(file.type.toLowerCase())) {
        path = 'image';
      }
    }

    if (path === 'document') {
      // Fallback detection using file extension when MIME type is missing/unreliable
      const ext = file.name.split('.').pop().toLowerCase();
      if (imageExts.includes(ext)) {
        path = 'image';
      }
    }

    if (path !== 'image') {
      throw new Error('Only image uploads are supported for scanning. Please choose a JPG, PNG, TIFF, WEBP, BMP, or GIF file.');
    }
    
    const token = localStorage.getItem('token');
    const headers = {};
    if (token) {
      headers['Authorization'] = `Bearer ${token}`;
    }
    
    const res = await fetch(`/scan/${path}`, {
      method: 'POST',
      headers,
      body: formData
    });
    return handleResponse(res);
  }
};
