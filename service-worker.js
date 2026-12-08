// 每次发布新版本时递增缓存名称末尾的版本号（例如 v2 改成 v3）。
const CACHE_NAME = "goal-todo-pwa-v2";
const STATIC_ASSETS = ["./", "./index.html", "./manifest.json", "./config.js", "./icon.png"];

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME)
      .then((cache) => cache.addAll(STATIC_ASSETS))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((key) => key !== CACHE_NAME).map((key) => caches.delete(key))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener("fetch", (event) => {
  const request = event.request;
  const url = new URL(request.url);
  // 不缓存跨域 Supabase API，避免账号和数据库响应被放进离线缓存。
  if (request.method !== "GET" || url.origin !== self.location.origin) return;

  // 网络优先：有网时获取最新页面；离线时才回退到本地缓存。
  event.respondWith(
    fetch(request)
      .then((response) => {
        if (response && response.ok) {
          const copy = response.clone();
          caches.open(CACHE_NAME).then((cache) => cache.put(request, copy));
        }
        return response;
      })
      .catch(() => caches.match(request).then((cached) => cached || caches.match("./index.html")))
  );
});
