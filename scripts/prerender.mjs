#!/usr/bin/env node
import { readFile, writeFile } from "node:fs/promises";
import path from "node:path";
import { pathToFileURL } from "node:url";

const root = process.cwd();
const indexPath = path.join(root, "dist", "client", "index.html");
const entryPath = path.join(root, "dist", "ssr", "entry-server.js");
const { render } = await import(pathToFileURL(entryPath));
const appHtml = render();
const template = await readFile(indexPath, "utf8");
const rootPlaceholder = '<div id="root"></div>';

if (!template.includes(rootPlaceholder)) {
  throw new Error("Unable to find the root placeholder in the built index.html");
}

await writeFile(indexPath, template.replace(rootPlaceholder, `<div id="root">${appHtml}</div>`), "utf8");
console.log("Prerendered homepage content into dist/client/index.html");
