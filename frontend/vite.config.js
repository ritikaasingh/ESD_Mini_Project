import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// The React app runs on http://localhost:5173.
// Any request starting with these paths is forwarded to Spring Boot on port 8080.
// Because the browser only ever talks to 5173, the login cookie just works (no CORS setup needed).
const BACKEND = 'http://localhost:8080';

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      '/api': BACKEND,           // our REST endpoints
      '/oauth2': BACKEND,        // start of "Sign in with Google"
      '/login/oauth2': BACKEND,  // Google redirects back here after login
    },
  },
});
