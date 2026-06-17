import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';

// https://vite.dev/config/
export default defineConfig({
  plugins: [
    react(),
    tailwindcss(),
  ],
  server: {
    proxy: {
      '/auth': 'http://localhost:8000',
      '/dashboard': 'http://localhost:8000',
      '/scan-history': 'http://localhost:8000',
      '/threat-reports': 'http://localhost:8000',
      '/settings': 'http://localhost:8000',
    },
  },
  build: {
    outDir: '../backend/app/static',
    emptyOutDir: true, // cleans old built assets before rebuilding
  },
});
