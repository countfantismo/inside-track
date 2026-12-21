# Inside Track for iPhone

This folder is the native iPhone app. It wraps the same web app that lives at the
repo root (`index.html`) using [Capacitor](https://capacitorjs.com), plus one small
native piece, `ios/App/App/SkiTrackPlugin.swift`, that records your ski day:

- **GPS keeps running with the phone locked** (background location, "While Using"
  permission, with the blue location pill showing while it records).
- **Vertical comes from the barometer**, anchored once to GPS altitude, which is far
  steadier than GPS height alone.
- The track is saved natively, one point per line, and a new day starts automatically
  each calendar day. The web view reads it back whenever the app comes to the foreground.

The website is unchanged: everything native only switches on inside the app.

## First build (on your Mac)

You need Xcode, Node 24 or newer (`brew install node`), and your Apple developer account.

```sh
git clone https://github.com/countfantismo/inside-track.git
cd inside-track/app
npm install
npm run sync      # copies the web app into the iOS project
npm run open      # opens Xcode
```

In Xcode:

1. Select the **App** project, then the **App** target, then **Signing & Capabilities**.
   Pick your **Team**. Change the bundle identifier if you like
   (it is `io.github.countfantismo.insidetrack`).
2. Plug in your iPhone, choose it as the run destination, and press **Run**.
   The first time, the iPhone asks you to turn on **Developer Mode**
   (Settings > Privacy & Security) and to trust the developer.
3. Open the **My day** tab, tap **Start tracking**, and allow location
   ("Allow While Using App") and Motion & Fitness.

## After changing the website

The app ships its own copy of `index.html`. After editing it at the repo root:

```sh
cd app
npm run sync
```

Then build again in Xcode. Bump **Version** or **Build** in the target's General tab
before each TestFlight upload.

## TestFlight (friends and family)

1. In [App Store Connect](https://appstoreconnect.apple.com), go to **Apps**, then **+**,
   then **New App**, and use the same bundle identifier.
2. In Xcode, choose **Any iOS Device**, then **Product > Archive**. Then
   **Distribute App > App Store Connect > Upload**.
3. Once processing finishes, add testers under **TestFlight**. External testers
   need a quick Beta App Review the first time.

## Files

| Path | What it is |
| --- | --- |
| `capacitor.config.json` | App id, name, and web folder |
| `copy-web.js` | Copies the site from the repo root into `www/` |
| `ios/App/App/SkiTrackPlugin.swift` | Native tracker and the view controller that registers it |
| `ios/App/App/Info.plist` | Location and motion permission text, background location mode |
| `www/`, `node_modules/` | Generated, not committed |
