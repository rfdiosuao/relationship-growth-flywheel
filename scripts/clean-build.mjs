#!/usr/bin/env node
import { rmSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const dist = path.join(root, "dist");

for (const target of [path.join(dist, "client"), path.join(dist, "ssr")]) {
  if (path.dirname(target) !== dist) {
    throw new Error(`Refusing to clean unexpected build path: ${target}`);
  }
  rmSync(target, { recursive: true, force: true });
}

console.log("Cleaned previous client and SSR build outputs");
