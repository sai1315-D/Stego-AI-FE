import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import Login from './pages/Login';
import Register from './pages/Register';
import Dashboard from './pages/Dashboard';
import { api } from './services/api';

// Route guard to ensure access only to authenticated users
function ProtectedRoute({ children }) {
  return api.isAuthenticated() ? children : <Navigate to="/login" replace />;
}

// Redirect already logged in users away from auth pages
function AnonymousRoute({ children }) {
  return !api.isAuthenticated() ? children : <Navigate to="/" replace />;
}

export default function App() {
  return (
    <Router>
      <Routes>
        <Route 
          path="/login" 
          element={
            <AnonymousRoute>
              <Login />
            </AnonymousRoute>
          } 
        />
        <Route 
          path="/register" 
          element={
            <AnonymousRoute>
              <Register />
            </AnonymousRoute>
          } 
        />
        <Route 
          path="/" 
          element={
            <ProtectedRoute>
              <Dashboard />
            </ProtectedRoute>
          } 
        />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </Router>
  );
}
