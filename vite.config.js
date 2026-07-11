import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';

// https://vite.dev/config/
export default defineConfig(({ mode }) => {
  // Load env file based on `mode` in the current working directory.
  const env = loadEnv(mode, process.cwd(), '');
  const backendUrl = env.VITE_API_URL || 'http://localhost:8000';

  return {
    plugins: [
      react(),
      tailwindcss(),
    ],
    server: {
      proxy: {
        '/auth': backendUrl,
        '/dashboard': backendUrl,
        '/scan-history': backendUrl,
        '/threat-reports': backendUrl,
        '/settings': backendUrl,
        '/scan': backendUrl,
      },
    },
    build: {
      outDir: '../backend/app/static',
      emptyOutDir: true, // cleans old built assets before rebuilding
    },
  };
});
