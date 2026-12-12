# Inside Track: app summary and design prompt

## App summary

**Inside Track** is a free, phone-first ski resort guide for skiers and snowboarders. It brings back the "Inside Track" pages from 2000s ski magazines: one page per resort that tells you where to ski on a powder day, the day after a storm, the premier runs, the expert terrain, hike-to terrain, hidden powder stashes, where to eat lunch and where to go for après. It also has a layer in the spirit of the r/skiing "honest trail maps": funny, true one-liners about what the brochure won't say.

It's a web app you add to your home screen (no app store), shared by link with friends, family and anyone who loves skiing. It's built to use on the mountain, with gloves on and poor signal.

**Content today:** 24 North American resorts, grouped as Rockies & Sierra, Canada West and The East. That includes all 21 Mountain Collective resorts in North America, plus Vail, Park City and Mammoth. Each resort has:
- Location, the passes it's on, and five key stats (vertical, acres, average snowfall, base/summit elevation, drive time from the airport)
- 8 tip categories with 2–3 tips each (bold name + one line)
- Local rules and pass notes (for example, "Mountain Collective: 2 days included, then 50% off; reservations required")
- 2–4 honest-map one-liners

**Screens and features:**
1. **Pickers.** A pass dropdown (All, Ikon, Epic, Mountain Collective, Indy) narrows a resort dropdown that's grouped by region. Each resort has its own shareable link.
2. **Guide.** A resort header with stats, filter chips for the 8 categories, tip cards, a local rules and pass notes box, and an honest trail map box.
3. **Trail map.** Opens the resort's official trail map, and saves a copy (image or PDF) to the phone for pinch-zoom with no signal.
4. **Live map.** A topo base map with runs colored by difficulty (green, blue, black, double black), lifts, terrain parks, food and restrooms. Each layer switches on and off. Inside Track tips appear as labelled pins, honest-map notes as sticky-note labels, plus a "you are here" dot and "You're on Main Street (blue)".
5. **Snow.** A headline like "20″ of snow in the next 7 days", a 7-day snowfall bar chart with temperatures and wind, and links to OpenSnow, the resort's snow report and the avalanche forecast.
6. **My day.** GPS tracking with start/stop, showing distance, vertical skied, top speed, time on the hill, and your line on the map.

**Technical constraints:** a single HTML file installed as a phone web app (home-screen icon, works offline). Light and dark mode. Must work from a 360px-wide phone up to a desktop. Large tap targets for gloves, high contrast for bright snow glare.

**Current look:** the magazine heritage. A near-black header band (#12171c) with white condensed heavy type (Archivo), Inter for body text, white or near-black backgrounds, and one accent color per resort (Alta red, Snowbird orange, Snowbasin blue…). Tips are bullets with small accent-colored triangles, under ruled section headings.

---

## Prompt for a design AI

> Design a mobile-first app called **Inside Track**: a ski resort guide inspired by the one-page "Inside Track" resort features in 2000s ski magazines, mixed with the irreverent "honest trail maps" from the r/skiing community. It's a free web app people add to their phone's home screen and use on the mountain: gloves on, bright snow glare, patchy signal. It also needs to look great when shared by link.
>
> **Audience:** passionate skiers and snowboarders, from friends-and-family trips to diehards chasing powder on Ikon, Epic and Mountain Collective passes.
>
> **Screens to design (phone, 390×844, light and dark):**
> 1. **Resort guide (home).** Pass picker (All / Ikon / Epic / Mountain Collective / Indy) and a resort picker grouped by region. A resort hero with name, location, pass badges and 5 stats (vertical, acres, avg. snowfall, elevation, airport drive). Then 8 tip sections: Powder day, Day after, Premier runs, Expert terrain, Hike-to terrain, Hidden stashes, Lunch, Après-ski. Each tip is a bold name plus one line, with a "Show on map" action. Filter chips turn sections on and off. Then a "Local rules / pass notes" callout and an "Honest trail map" panel with witty one-liners.
> 2. **Official trail map.** A full-screen, pinch-zoom viewer for the resort's painted trail map, a button to open the official map, and "Save to this phone" for offline use, with tabs if there are several maps (front side / back bowls). Include the empty state for when nothing is saved yet.
> 3. **Live map.** A topo map with toggleable layers: green / blue / black / double-black runs, lifts, terrain parks, food, restrooms, Inside Track pins, and an "Honest map" layer drawn as hand-written sticky notes. A "you are here" dot and a status bar: "You're on Main Street (blue)".
> 4. **Snow.** A big headline ("20″ in the next 7 days"), a 7-day snowfall bar chart with temperatures and wind, a "best powder morning" callout, and links to OpenSnow, the resort snow report and the avalanche forecast.
> 5. **My day.** A big start/stop tracking button, live stats (distance, vertical, top speed, time on the hill) and today's line on the map.
>
> Also design the **app icon**, shown at 1024px and at 60px on a home screen, and a **link-preview image** (1200×630) for sharing.
>
> **Visual direction:** modern editorial. It should feel like a premium ski magazine page rebuilt as an app, not a generic weather or fitness app. Use heavy condensed display type for resort names and section heads, a clean sans for body text, generous ruled dividers, and one bold accent color per resort (Alta red #c62828, Snowbird orange #d9531e, Snowbasin blue #1d5fa8, Big Sky copper #b5651d). Keep the base palette near-black (#12171c) and snow white. The honest-map elements can break the grid: hand-drawn, sticker-like, a little irreverent. Trail difficulty uses the standard North American symbols (green circle, blue square, black diamond, double black diamond).
>
> **Practical rules:** tap targets at least 48px for gloved hands, high contrast for outdoor glare, readable at arm's length, bottom tab bar (Guide · Trail map · Live map · Snow · My day) reachable with one thumb. Show realistic content using Alta Ski Area: Powder day: "Ballroom, first. Collins lift, through the traverse gates into the big open bowl under Mt. Baldy." Honest map: "High Traverse — Cardio class with a view. Do not stop. Do not look down." Stats: 2,538 ft vertical · 2,614 acres · 543″ snowfall · 8,530 ft base · 11,068 ft Mt. Baldy.
>
> **Avoid:** purple gradients, glassmorphism, emoji icons, stock photos of skiers, and anything that looks like an official resort app or uses resort logos.
