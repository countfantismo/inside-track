// Copies the web app from the repo root into www/ for the native build.
// The site itself is edited at the repo root; never edit www/ by hand.
const fs = require("fs"), path = require("path");
const root = path.join(__dirname, ".."), out = path.join(__dirname, "www");
fs.rmSync(out, { recursive: true, force: true });
fs.mkdirSync(out);
for (const f of ["index.html", "manifest.webmanifest", "favicon.png", "apple-touch-icon.png", "icon-192.png", "icon-512.png"])
  fs.copyFileSync(path.join(root, f), path.join(out, f));
console.log("Copied web app to www/");
