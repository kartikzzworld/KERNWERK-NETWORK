
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import { VitePWA } from "vite-plugin-pwa";

export default defineConfig({
  plugins: [
    react(),
    VitePWA({
      registerType: "autoUpdate",
      manifest: {
        name: "KERNWERK NETWORK",
        short_name: "KERNWERK",
        description: "Private social networking and messaging",
        theme_color: "#315ee8",
        background_color: "#f5f7fb",
        display: "standalone",
        start_url: "/"
      }
    })
  ]
});
