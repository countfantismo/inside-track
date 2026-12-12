# Inside Track

A phone-first ski resort guide in the spirit of the old magazine "Inside Track" pages, with r/skiing-style honest trail map notes.

- **Guide:** powder day, day after, premier runs, expert terrain, hike-to terrain, hidden stashes, lunch and après for 131 North American resorts: the Alta/Snowbird/Snowbasin/Big Sky pages plus the Mountain Collective, Epic, Ikon and Indy Inside Track pages. Resorts are grouped by region. Filter by pass (Ikon, Epic, Mountain Collective, Indy) and resort.
- **Home mountain:** tap **☆ Make this my home mountain** on any resort. The app then opens to it, lists it first in the resort menu, and shows a **⌂** button to jump back while you browse other resorts. A shared link to a resort still opens that resort.
- **Trail map:** opens the resort's official trail map, and saves a copy (image or PDF) to the phone for offline pinch-zoom. Line the map up once (tap two or more lift tops/bottoms or spots you are standing on) and "Show me on this map" puts your GPS position on it as a blue dot.
- **Live map:** a 3D mountain view that looks up the slope from the base, like a painted trail map, with shaded snow relief, forests, peak names and run names written along the runs. Toggle green / blue / black / double-black runs, lifts, terrain parks, food and restrooms, plus Inside Track pins and an honest-map layer. A **Top down** button switches to a flat north-up map. Phones without 3D support get a flat topo map instead. Run data comes from OpenStreetMap and is saved on the phone for a week, so it loads with patchy signal.
- **Snow:** 7-day forecast at the base and the summit (each resort's own elevations), with snow estimated from four weather models (European, American, German, Canadian via Open-Meteo, free, no key) so you can see how much they agree. Also: snow in the last 24 hours and 3 days, best powder morning, snow level, gusts, and links to radar (Windy), NWS or Environment Canada, OpenSnow, webcams and the avalanche forecast.
- **My day:** GPS tracking of distance, vertical, top speed and your line on the map. Data stays on the phone.

The app is `index.html`, plus a home-screen icon (`icon-*.png`, `apple-touch-icon.png`, `favicon.png`), `manifest.webmanifest` and `sw.js` for offline use. No build step, no accounts.

Once hosted, the app works offline: the guide, your saved trail maps, and any resort's live map you've already opened all load with no signal. The forecast and new map areas need a connection.

## Put it online (free, about 5 minutes)

GPS, the live map and the forecast need the app served from a real `https://` address.

**GitHub Pages:** create a public repo, upload `index.html`, then go to Settings → Pages → Deploy from branch `main` / root. Your app appears at `https://<you>.github.io/<repo>/`.

**Netlify Drop:** drag the folder onto https://app.netlify.com/drop.

Then, on the phone, open the link and add it to the home screen. On iPhone: Share → Add to Home Screen. On Android (Chrome): ⋮ menu → Add to Home screen or Install app; on Samsung Internet: ☰ → Add page to → Home screen. The app also has these steps under **Add this app to your phone** at the bottom of every resort page. It then opens full-screen like an app.

Link straight to a resort with a hash, e.g. `…/#snowbird`, `…/#bigsky`.

## Map services used

All free, no accounts: OpenStreetMap run data (Overpass), OpenFreeMap base map and fonts, AWS Terrain Tiles for elevation, MapLibre GL for 3D, OpenTopoMap and Leaflet for the flat fallback, Open-Meteo for forecasts.

Each resort's viewing direction (which way you face looking up the mountain) is set in `VB` in `index.html`; adjust it if a resort looks turned the wrong way.

## Add a resort

Copy one entry in the `R` array in `index.html`:

- `passes`: any of `ikon`, `epic`, `mc`, `indy`
- `bb`: bounding box `[south, west, north, east]` for the map data
- `c`: lat/lon for the forecast
- `t`: tips by category. Each tip is `[title, text, name to pin on the map]`
- `h`: honest-map one-liners

Set `draft:true` until someone who skis there has checked it.

## Saving the official trail map to your phone

**iPhone**
1. On the Trail map tab, tap **Open the official trail map** and find the map on the resort's site.
2. If it's a picture, press and hold on it and tap **Save to Photos**. If it's a PDF, tap Share → **Save to Files** → **On My iPhone**.
3. Back in the app, tap **Save a map to this phone**, then **Photo Library** (picture) or **Choose File** → Browse → **On My iPhone** (PDF). If the file is not listed, type part of its name in the picker's Search box.

Safari's Download button saves to iCloud Drive by default, which won't open without a signal; Save to Photos is the easy way.

**Android**
1. Tap **Open the official trail map** and find the map.
2. Press and hold the picture and tap **Download image** (or **Copy image**, then **Paste a copied map** in the app). For a PDF, tap it; if it opens in a viewer, use the ⋮ menu or the ↓ arrow to **Download**.
3. Back in the app, tap **Save a map to this phone**, choose **Files** (or Browse / Documents) → **Downloads**, or **Photos / Gallery** for pictures. If the file is not listed, tap the 🔍 search icon and type part of its name.

The map is then stored inside the app and opens with no signal. The **How?** button on the Trail map tab shows these steps any time.

## Corrections

Know a mountain better than this app does? Tap **Suggest a correction** at the bottom of any resort page, or [open an issue](https://github.com/countfantismo/inside-track/issues/new). Local knowledge is what makes these pages good.

## Disclaimer

Inspired by the old Inside Track pages in Skiing magazine. Not affiliated with Skiing magazine or any resort. Trail maps belong to the resorts; the app links to them and never hosts copies. Tips are not a substitute for local knowledge or avalanche training: check patrol openings, gate rules and the avalanche forecast before skiing hike-to or sidecountry terrain.
