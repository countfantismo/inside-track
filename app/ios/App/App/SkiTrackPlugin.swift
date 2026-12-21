import Foundation
import Capacitor
import CoreLocation
import CoreMotion

/// Records a ski day natively so it keeps going with the phone locked.
///
/// The track lives in a JSON-lines file in Application Support, one point per line:
///   [lat, lon, gpsAltitude, timeMs, speed, horizontalAccuracy, verticalAccuracy, baroAltitude]
/// The same layout the web app uses, so its stats code reads both.
/// baroAltitude is the barometer's relative altitude, anchored once to a good GPS altitude.
/// The web view syncs with getPoints() whenever it comes back to the foreground.
@objc(SkiTrackPlugin)
public class SkiTrackPlugin: CAPPlugin, CAPBridgedPlugin, CLLocationManagerDelegate {
    public let identifier = "SkiTrackPlugin"
    public let jsName = "SkiTrack"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "start", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "stop", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "status", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getPoints", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "clear", returnType: CAPPluginReturnPromise)
    ]

    private var manager: CLLocationManager?
    private let altimeter = CMAltimeter()
    private var relAlt: Double?
    private var baroAnchor: Double?
    private var tracking = false
    private var pendingStart: CAPPluginCall?
    private var backgroundSession: AnyObject?
    private var points: [[Any]] = []

    private let minMove = 8.0      // metres between stored points
    private let minClimb = 3.0     // metres of altitude change that also stores a point
    private let maxAccuracy = 50.0 // ignore fixes worse than this (metres)

    // MARK: storage

    private lazy var dir: URL = {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SkiTrack", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }()
    private var dayFile: URL { dir.appendingPathComponent("day.jsonl") }
    private var prevFile: URL { dir.appendingPathComponent("prev.jsonl") }

    override public func load() {
        if let text = try? String(contentsOf: dayFile, encoding: .utf8) {
            for line in text.split(separator: "\n") {
                if let data = line.data(using: .utf8),
                   let p = try? JSONSerialization.jsonObject(with: data) as? [Any] {
                    points.append(p)
                }
            }
        }
    }

    private func append(_ p: [Any]) {
        points.append(p)
        guard let data = try? JSONSerialization.data(withJSONObject: p),
              var line = String(data: data, encoding: .utf8) else { return }
        line += "\n"
        if let h = try? FileHandle(forWritingTo: dayFile) {
            h.seekToEndOfFile()
            h.write(line.data(using: .utf8)!)
            try? h.close()
        } else {
            try? line.write(to: dayFile, atomically: true, encoding: .utf8)
        }
    }

    /// A new calendar day: keep yesterday as prev.jsonl and start empty.
    private func rotate() {
        try? FileManager.default.removeItem(at: prevFile)
        try? FileManager.default.moveItem(at: dayFile, to: prevFile)
        points = []
        baroAnchor = nil
    }

    private func json(_ value: Any) -> String {
        guard let d = try? JSONSerialization.data(withJSONObject: value),
              let s = String(data: d, encoding: .utf8) else { return "[]" }
        return s
    }

    // MARK: JS methods

    @objc func start(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            let m = self.makeManager()
            switch m.authorizationStatus {
            case .notDetermined:
                self.pendingStart = call
                m.requestWhenInUseAuthorization()
            case .denied, .restricted:
                call.reject("Location permission was declined.", "DENIED")
            default:
                self.begin()
                call.resolve(["tracking": true])
            }
        }
    }

    @objc func stop(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            self.end()
            call.resolve(["tracking": false])
        }
    }

    @objc func status(_ call: CAPPluginCall) {
        call.resolve(["tracking": tracking])
    }

    @objc func getPoints(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            call.resolve(["json": self.json(self.points), "tracking": self.tracking])
        }
    }

    @objc func clear(_ call: CAPPluginCall) {
        DispatchQueue.main.async {
            self.points = []
            self.baroAnchor = nil
            try? FileManager.default.removeItem(at: self.dayFile)
            call.resolve()
        }
    }

    // MARK: tracking

    private func makeManager() -> CLLocationManager {
        if let m = manager { return m }
        let m = CLLocationManager()
        m.delegate = self
        m.desiredAccuracy = kCLLocationAccuracyBest
        m.distanceFilter = 5
        m.activityType = .fitness
        m.pausesLocationUpdatesAutomatically = false
        manager = m
        return m
    }

    private func begin() {
        guard !tracking else { return }
        let m = makeManager()
        m.allowsBackgroundLocationUpdates = true
        m.showsBackgroundLocationIndicator = true
        m.startUpdatingLocation()
        if #available(iOS 17.0, *) {
            backgroundSession = CLBackgroundActivitySession()
        }
        if CMAltimeter.isRelativeAltitudeAvailable() {
            relAlt = nil
            baroAnchor = nil
            altimeter.startRelativeAltitudeUpdates(to: .main) { [weak self] data, _ in
                if let d = data { self?.relAlt = d.relativeAltitude.doubleValue }
            }
        }
        tracking = true
    }

    private func end() {
        manager?.stopUpdatingLocation()
        manager?.allowsBackgroundLocationUpdates = false
        altimeter.stopRelativeAltitudeUpdates()
        if #available(iOS 17.0, *) {
            (backgroundSession as? CLBackgroundActivitySession)?.invalidate()
        }
        backgroundSession = nil
        relAlt = nil
        tracking = false
    }

    public func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        guard let call = pendingStart else { return }
        switch m.authorizationStatus {
        case .notDetermined:
            return
        case .authorizedWhenInUse, .authorizedAlways:
            pendingStart = nil
            begin()
            call.resolve(["tracking": true])
        default:
            pendingStart = nil
            call.reject("Location permission was declined.", "DENIED")
        }
    }

    public func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {
        notifyListeners("trackError", data: ["message": error.localizedDescription])
    }

    public func locationManager(_ m: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        for loc in locations {
            guard tracking, loc.horizontalAccuracy >= 0, loc.horizontalAccuracy <= maxAccuracy else { continue }
            let tMs = loc.timestamp.timeIntervalSince1970 * 1000

            if let last = points.last, let lt = last[3] as? Double,
               !Calendar.current.isDate(Date(timeIntervalSince1970: lt / 1000), inSameDayAs: loc.timestamp) {
                rotate()
                notifyListeners("newDay", data: [:])
            }

            let goodAlt = loc.verticalAccuracy >= 0
            var baro: Any = NSNull()
            if let r = relAlt {
                if baroAnchor == nil, goodAlt, loc.verticalAccuracy <= 15 { baroAnchor = loc.altitude - r }
                if let a = baroAnchor { baro = a + r }
            }

            if let last = points.last,
               let la = last[0] as? Double, let lo = last[1] as? Double, let lt = last[3] as? Double {
                let moved = CLLocation(latitude: la, longitude: lo).distance(from: loc)
                var climbed = 0.0
                if let b = baro as? Double, let lb = last[7] as? Double { climbed = abs(b - lb) }
                else if goodAlt, let lg = last[2] as? Double { climbed = abs(loc.altitude - lg) }
                if moved <= minMove && climbed <= minClimb && tMs - lt < 30_000 { continue }
            }

            let p: [Any] = [
                loc.coordinate.latitude,
                loc.coordinate.longitude,
                goodAlt ? loc.altitude : NSNull(),
                tMs,
                loc.speed >= 0 ? loc.speed : NSNull(),
                loc.horizontalAccuracy,
                goodAlt ? loc.verticalAccuracy : NSNull(),
                baro
            ]
            append(p)
            notifyListeners("point", data: ["json": json(p)])
        }
    }
}

/// The app's web view controller, with the ski tracker registered.
class InsideTrackViewController: CAPBridgeViewController {
    override func capacitorDidLoad() {
        bridge?.registerPluginInstance(SkiTrackPlugin())
    }
}
