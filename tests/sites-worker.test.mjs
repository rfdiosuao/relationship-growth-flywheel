import assert from "node:assert/strict";
import { access, readFile } from "node:fs/promises";
import test from "node:test";
import worker from "../worker/index.js";

test("serves existing static assets without a fallback", async () => {
  const calls = [];
  const response = await worker.fetch(new Request("https://example.test/assets/app.js"), {
    ASSETS: {
      fetch: async (request) => {
        calls.push(new URL(request.url).pathname);
        return new Response("asset", { status: 200 });
      },
    },
  });

  assert.equal(response.status, 200);
  assert.deepEqual(calls, ["/assets/app.js"]);
});

test("falls back to index.html for an unknown app route", async () => {
  const calls = [];
  const response = await worker.fetch(
    new Request("https://example.test/flow/step-two?source=share", {
      headers: { accept: "text/html" },
    }),
    {
      ASSETS: {
        fetch: async (request) => {
          const url = new URL(request.url);
          calls.push(url.pathname + url.search);
          return new Response(url.pathname === "/index.html" ? "app" : "missing", {
            status: url.pathname === "/index.html" ? 200 : 404,
          });
        },
      },
    },
  );

  assert.equal(response.status, 200);
  assert.deepEqual(calls, ["/flow/step-two?source=share", "/index.html"]);
});

test("does not turn missing API or write requests into the app shell", async () => {
  for (const request of [
    new Request("https://example.test/api/missing", { headers: { accept: "application/json" } }),
    new Request("https://example.test/flow", { method: "POST", headers: { accept: "text/html" } }),
  ]) {
    let calls = 0;
    const response = await worker.fetch(request, {
      ASSETS: {
        fetch: async () => {
          calls += 1;
          return new Response("missing", { status: 404 });
        },
      },
    });

    assert.equal(response.status, 404);
    assert.equal(calls, 1);
  }
});

test("emits the files required by Sites packaging", async () => {
  await access(new URL("../dist/client/index.html", import.meta.url));
  await access(new URL("../dist/server/index.js", import.meta.url));
  await access(new URL("../dist/.openai/hosting.json", import.meta.url));
});

test("prerenders indexable homepage content and SEO metadata", async () => {
  const html = await readFile(new URL("../dist/client/index.html", import.meta.url), "utf8");
  const schemaMatch = html.match(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/);

  assert.match(html, /<h1>微信里刚加了很多人/);
  assert.match(html, /rel="canonical" href="https:\/\/rfdiosuao\.github\.io\/relationship-growth-flywheel\/"/);
  assert.match(html, /application\/ld\+json/);
  assert.match(html, /github\.com\/rfdiosuao\/relationship-growth-flywheel/);
  assert.doesNotMatch(html, /预约增长|预约诊断/);
  assert.ok(schemaMatch, "JSON-LD schema must be present");

  const schema = JSON.parse(schemaMatch[1]);
  assert.deepEqual(schema["@graph"].map((item) => item["@type"]), ["WebSite", "SoftwareSourceCode", "FAQPage"]);
});

test("emits crawler discovery files", async () => {
  const robots = await readFile(new URL("../dist/client/robots.txt", import.meta.url), "utf8");
  const sitemap = await readFile(new URL("../dist/client/sitemap.xml", import.meta.url), "utf8");
  const llms = await readFile(new URL("../dist/client/llms.txt", import.meta.url), "utf8");

  assert.match(robots, /Sitemap: https:\/\/rfdiosuao\.github\.io\/relationship-growth-flywheel\/sitemap\.xml/);
  assert.match(sitemap, /<loc>https:\/\/rfdiosuao\.github\.io\/relationship-growth-flywheel\/<\/loc>/);
  assert.match(llms, /关系增长飞轮/);
});
