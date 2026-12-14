const CACHE_NAME='city-life-india-shell-v1';
const APP_SHELL=['./','./index.html','./manifest.webmanifest','./icon.svg'];
self.addEventListener('install',event=>{
 event.waitUntil(caches.open(CACHE_NAME).then(cache=>cache.addAll(APP_SHELL)).then(()=>self.skipWaiting()));
});
self.addEventListener('activate',event=>{
 event.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(key=>key!==CACHE_NAME).map(key=>caches.delete(key)))).then(()=>self.clients.claim()));
});
self.addEventListener('fetch',event=>{
 const request=event.request;
 if(request.method!=='GET')return;
 const url=new URL(request.url);
 if(url.origin===self.location.origin){
  event.respondWith((async()=>{
   const cache=await caches.open(CACHE_NAME);
   if(request.mode==='navigate'){
    try{const fresh=await fetch(request);cache.put('./index.html',fresh.clone());return fresh;}
    catch{return (await cache.match('./index.html'))||Response.error();}
   }
   const cached=await cache.match(request);
   if(cached)return cached;
   try{const fresh=await fetch(request);if(fresh.ok)cache.put(request,fresh.clone());return fresh;}
   catch{return cached||Response.error();}
  })());
  return;
 }
 // Cache successful cross-origin JavaScript modules (e.g. Three.js) after first online load.
 if(request.destination==='script'){
  event.respondWith((async()=>{
   const cache=await caches.open(CACHE_NAME);
   try{const fresh=await fetch(request);if(fresh.ok)cache.put(request,fresh.clone());return fresh;}
   catch{return (await cache.match(request))||Response.error();}
  })());
 }
});
