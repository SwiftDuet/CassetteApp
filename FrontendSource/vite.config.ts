import { svelte } from "@sveltejs/vite-plugin-svelte"
import { defineConfig } from "vite"

// The page goes into Sources/Frontend, which Scripts/Run.py packs into Sources/FrontendCassette/Main.cassette. Vite
// doesn't empty that directory, because that would remove its .gitignore: Scripts/BuildFrontend.py does, keeping the
// .gitignore. In development, `npm run dev` serves the page at http://localhost:5173, which the application shows with
// its HotReloadable trait, on that port and no other.
export default defineConfig({
  plugins: [svelte()],
  base: "./",
  server: {
    host: "localhost",
    port: 5173,
    strictPort: true,
  },
  build: {
    outDir: "../Sources/Frontend",
    emptyOutDir: false,
    target: "safari17",
  },
})
