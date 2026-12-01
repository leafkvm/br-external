// Store one representation per asset. The server serves gzip directly or
// decompresses on demand. Keep the SPA entry document for its direct reader.
const fs = require("node:fs");
const path = require("node:path");
const { gzipSync } = require("node:zlib");

function precompress(root) {
  const extensions = new Set([".js", ".css", ".html", ".wasm", ".svg", ".json", ".txt"]);
  let saved = 0;
  let count = 0;
  function walk(directory) {
    for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
      const file = path.join(directory, entry.name);
      if (entry.isDirectory()) {
        walk(file);
      } else if (
        entry.isFile() &&
        file !== path.join(root, "index.html") &&
        extensions.has(path.extname(file))
      ) {
        const original = fs.readFileSync(file);
        const compressed = gzipSync(original, { level: 9 });
        // A rerun over a rebuilt tree must not leave a stale gzip variant.
        fs.rmSync(`${file}.gz`, { force: true });
        if (compressed.length >= original.length) continue;
        const stat = fs.statSync(file);
        fs.writeFileSync(`${file}.gz`, compressed, { mode: stat.mode });
        fs.utimesSync(`${file}.gz`, stat.atime, stat.mtime);
        fs.unlinkSync(file);
        saved += original.length - compressed.length;
        count++;
      }
    }
  }
  walk(root);
  return { count, saved };
}

if (require.main === module) {
  if (process.argv.length !== 3) {
    throw new Error("Usage: node precompress.cjs <static-directory>");
  }
  const { count, saved } = precompress(path.resolve(process.argv[2]));
  console.log(`Precompressed ${count} frontend files; saved ${saved} bytes`);
}

module.exports = { precompress };
