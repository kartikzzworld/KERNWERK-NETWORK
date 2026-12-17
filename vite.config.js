
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import { VitePWA } from "vite-plugin-pwa";

export default defineConfig({
  plugins: [
    react(),
    VitePWA({
      registerType: "autoUpdate",
      manifest: {
        name: "KERNWERK — Your World. Your People. Your Universe.",
        short_name: "KERNWERK",
        description: "Not another social network. A universe built around your connections.",
        theme_color: "#7657e8",
        background_color: "#f5f7fb",
        display: "standalone",
        start_url: "/"
      }
    })
  ]
});
