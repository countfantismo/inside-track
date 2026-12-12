// Offline support: the app shell and libraries come from cache when there's no signal.
// Map tiles, map data and forecasts use the network first, then fall back to cache.
const V="inside-track-v17";
const SHELL=["./","./index.html","./manifest.webmanifest","./icon-192.png","./icon-512.png","./apple-touch-icon.png","./favicon.png"];
const LIBS=[
 "https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js","https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.css",
 "https://cdn.jsdelivr.net/npm/maplibre-gl@4.7.1/dist/maplibre-gl.js","https://cdn.jsdelivr.net/npm/maplibre-gl@4.7.1/dist/maplibre-gl.css"];
self.addEventListener("install",e=>{e.waitUntil((async()=>{const c=await caches.open(V);await c.addAll(SHELL);await Promise.all(LIBS.map(u=>c.add(u).catch(()=>{})));await self.skipWaiting()})())});
self.addEventListener("activate",e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim()))});
self.addEventListener("fetch",e=>{
 const r=e.request;if(r.method!=="GET")return;
 const u=new URL(r.url);
 const live=/open-meteo|tile\.opentopomap|openfreemap|elevation-tiles-prod/.test(u.hostname+u.pathname);
 if(live){e.respondWith(fetch(r).then(res=>{const c=res.clone();if(res.ok||res.type==="opaque")caches.open(V).then(x=>x.put(r,c));return res}).catch(()=>caches.match(r)));return}
 // App shell: network first so updates arrive, cache when offline
 // Our own files skip the browser's short-term cache, so a new version shows up the next time the app opens
 const own=u.origin===location.origin;
 e.respondWith((own?fetch(r.url,{cache:"no-cache"}):fetch(r)).then(res=>{const c=res.clone();if(res.ok||res.type==="opaque")caches.open(V).then(x=>x.put(r,c));return res}).catch(()=>caches.match(r).then(m=>m||(r.mode==="navigate"?caches.match("./index.html"):Response.error()))));
});
