'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"index.html": "b2a0d6a1409a88a1ae64ac097678a752",
"/": "b2a0d6a1409a88a1ae64ac097678a752",
"videos.json": "d856684441244787d5c86580b7444653",
"naver155bf3820bbdbcd662c521332947980e.html": "f0a5cb1ea168c9cc28d3e41fd9bbf4a5",
"pages.css": "ee700504116e52be2a98df237b630472",
"manifest.json": "6b84b6a1f2aa88ec41de635f1239b3db",
"gaehang/index.html": "9e0a3ebe4d7f9bf7c5a448c68905ea7b",
"version.json": "1bba3902787f10d5b32ac1dbf0388394",
"robots.txt": "29f4b4fd51230d1948c69d89335620ad",
"flutter.js": "f31737fb005cd3a3c6bd9355efd33061",
"association/index.html": "11c9b43edc7337d849d598f72582464f",
"058dd1f139085ee9700ac63f93417644.txt": "f2cc266eb4206da6d1f490b7681e793f",
"og.png": "07ee1da53e6f471d9b844575fe56bd96",
"assets/AssetManifest.bin": "16a2932edd71f16bbf23f44fb277b4f5",
"assets/fonts/MaterialIcons-Regular.otf": "4b04e13d9117bbc681f1f7cc25e9d238",
"assets/NOTICES": "91d16ed56d9d011197ba09644e3e0ca7",
"assets/AssetManifest.bin.json": "0da07114f023e7fe63377336c9496f75",
"assets/assets/fonts/KoddiUDOnGothic-Bold.woff": "14fb1ac099bb456ba6a617d865755a18",
"assets/assets/fonts/KoddiUDOnGothic-Regular.woff": "3fae84581517d4d807a3b3829ca4cd96",
"assets/assets/images/bllogo.png": "20a65751cde78d17f576a46a7f012428",
"assets/assets/images/EXPO.jpg": "f2ecf0d976a57f8e5d382df6a2343a7d",
"assets/assets/images/nationallogo.jpg": "f1778bf897dce86bf5b66689e82f2391",
"assets/assets/images/orgchart.png": "d898e699230e8c4a91cde315afa096e7",
"assets/assets/images/symbol.png": "e0277fd55703763600d29a70f9a0e41e",
"assets/assets/images/withus/japan1b.jpg": "79825bb083605727a9260fca7b3f0d9c",
"assets/assets/images/withus/cook1b.jpg": "a1d60538ac1e6d550d33d9d423b95d5e",
"assets/assets/images/withus/cook4a.jpg": "c7a6902ede3e3d0a59e2e306292722e8",
"assets/assets/images/withus/meeting.jpg": "cb891d2d8d1389d173cbb96615c50bdf",
"assets/assets/images/withus/incheon3b.jpg": "e6db8a86f19954ebc8d9deae79dede9b",
"assets/assets/images/withus/incheon2b.jpg": "36bee4606e4c695202acf0e3561c5d5f",
"assets/assets/images/withus/japan1a.jpg": "d981be6a69083ae030ddd54c6224922c",
"assets/assets/images/withus/nation2b.jpg": "373d1ee2bb2f76d64e57c58ff70821d4",
"assets/assets/images/withus/incheon3a.jpg": "8eeefc9e0e818ba80d54536d03b6da57",
"assets/assets/images/withus/cook3a.jpg": "1e7a822da719e0e1d5a1d5eab6eba229",
"assets/assets/images/withus/cook1a.jpg": "e6b9d76122cdcd8e058664dbaeae961e",
"assets/assets/images/withus/cook9b.jpg": "db0ef5325083a51c70cdb8c9399fe4eb",
"assets/assets/images/withus/incheon1a.jpg": "53998755f23b0cacda21182f64944e08",
"assets/assets/images/withus/incheon2a.jpg": "9cb5cb86b951cf484d89f70018770d19",
"assets/assets/images/withus/incheon1b.jpg": "37fd34ad5eb3f5f96ebfc6b5c1d46593",
"assets/assets/images/withus/cook7a.jpg": "5e0b82d96d26a18ae04243718c787fe1",
"assets/assets/images/withus/cook4b.jpg": "0d0bf44019b9e6e6adfb5620418ad915",
"assets/assets/images/withus/cook6b.jpg": "19ba153740deaed6764aec81ec0b08cc",
"assets/assets/images/withus/cook9a.jpg": "24e0ccd9dfb7c5d44ec328124876d205",
"assets/assets/images/withus/cook3b.jpg": "3699b70cd8784764079fcacc0e3120ec",
"assets/assets/images/withus/japan1c.jpg": "54d9ade194fdc1fa0233ccbe79392ba3",
"assets/assets/images/withus/cook2a.jpg": "b6875650333537dde4bd0a8ef449963c",
"assets/assets/images/withus/cook7b.jpg": "f715f184f47bdc8d6491e104ee948d53",
"assets/assets/images/withus/nation1a.jpg": "8910f3cfb1689a8a42ac5da2b3d8bf8f",
"assets/assets/images/withus/nation2a.jpg": "c9baca5187b2ea22c3cc5fdc4ab06ae0",
"assets/assets/images/withus/cook2b.jpg": "e8d662056260846413fc30b7ef2da90b",
"assets/assets/images/withus/nation1b.jpg": "101af41f6fb29d9574ecbb76d3c34056",
"assets/assets/images/withus/cook6a.jpg": "692f379d99bfa8f804bc1fc68c69c7e3",
"assets/assets/images/logo.png": "290dfe1a3d81daff22e78152d9b7fe9e",
"assets/assets/images/%25ED%2598%2591%25ED%259A%258C%25EC%2586%258C%25EA%25B0%259C.pdf": "64edebc973dd052482874e55a0caf5d0",
"assets/assets/images/hero/craft.jpg": "eb86e7b251f27c034eee8463e857abea",
"assets/assets/images/hero/game.jpg": "15dbbb7406b3f9fa57972a98e3d91c93",
"assets/assets/images/hero/read.jpg": "b6d688a0dfb12e4d6c08b10e8a0a2898",
"assets/assets/images/hero/drink.jpg": "5452c2c5bfcdbcc7c9447d4f72189aa1",
"assets/assets/images/hero/draw.jpg": "e4d90319cdf9e50f910676c76a866a49",
"assets/assets/images/hero/cook.jpg": "e4dd27b2c5a9734408f9f3c5542b6418",
"assets/assets/images/icaofd.org__page_id=310.png": "2e8d096bb619bce16d0659b0a3348537",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "e986ebe42ef785b27164c36a9abc7818",
"assets/packages/youtube_player_iframe/assets/player.html": "663ba81294a9f52b1afe96815bb6ecf9",
"assets/FontManifest.json": "dc3d03800ccca4601324923c0b1d6d57",
"assets/AssetManifest.json": "ca86665d9a740dc6bb0fb5cc5af21381",
"icons/Icon-192.png": "ac9a721a12bbc803b44f645561ecb1e1",
"icons/Icon-512.png": "96e752610906ba2a93c65f8abe1645f1",
"icons/Icon-maskable-512.png": "301a7604d45b3e739efc881eb04896ea",
"icons/Icon-maskable-192.png": "c457ef57daa1d16f64b27b786ec2ea3c",
"canvaskit/skwasm_st.js": "d1326ceef381ad382ab492ba5d96f04d",
"canvaskit/skwasm.js": "9fa2ffe90a40d062dd2343c7b84caf01",
"canvaskit/skwasm.worker.js": "bfb704a6c714a75da9ef320991e88b03",
"canvaskit/chromium/canvaskit.js": "87325e67bf77a9b483250e1fb1b54677",
"canvaskit/chromium/canvaskit.js.symbols": "a012ed99ccba193cf96bb2643003f6fc",
"canvaskit/chromium/canvaskit.wasm": "b1ac05b29c127d86df4bcfbf50dd902a",
"canvaskit/canvaskit.js": "5fda3f1af7d6433d53b24083e2219fa0",
"canvaskit/skwasm_st.js.symbols": "c7e7aac7cd8b612defd62b43e3050bdd",
"canvaskit/skwasm_st.wasm": "56c3973560dfcbf28ce47cebe40f3206",
"canvaskit/skwasm.js.symbols": "262f4827a1317abb59d71d6c587a93e2",
"canvaskit/canvaskit.js.symbols": "48c83a2ce573d9692e8d970e288d75f7",
"canvaskit/skwasm.wasm": "9f0c0c02b82a910d12ce0543ec130e60",
"canvaskit/canvaskit.wasm": "1f237a213d7370cf95f443d896176460",
"favicon.png": "20a65751cde78d17f576a46a7f012428",
"withus-leaflet.pdf": "f4f4b0762279e63e0483241e6848f473",
"naver587c78d83d23460b6d01e41e707d7010.html": "d41b0241b4f591ad0cf07d4b7047ed50",
"flutter_bootstrap.js": "1fbcd42f58ead787d86b8af52a95f5fd",
"main.dart.js": "ddf6587c2dcbcf517f745502f0b09596",
"sitemap.xml": "2e1674983a82e3484b776eec16311130",
"google557ee858f91256f9.html": "576056c21cc70ff3f8bea0f9be31296c",
"ggumdang/index.html": "63aca28d819ffd85eef6c83f28087f26"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
