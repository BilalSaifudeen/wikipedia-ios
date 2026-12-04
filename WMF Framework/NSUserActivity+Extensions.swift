import CoreLocation
import Foundation

public extension NSUserActivity {
    @objc var shouldSkipOnboarding: Bool {
        // Another app asked to show a specific location in Places: go straight there.
        if placesDeepLink != nil {
            return true
        }

        guard let path = webpageURL?.wikiResourcePath,
              let languageCode = webpageURL?.wmf_languageCode else {
            return false
        }

        let namespaceAndTitle = path.namespaceAndTitleOfWikiResourcePath(with: languageCode)
        let namespace = namespaceAndTitle.0
        let title = namespaceAndTitle.1

        return namespace == .special && title == "ReadingLists"
    }

    /// The location requested by a `wikipedia://places?lat=…&lon=…` link, if this is a Places activity with
    /// valid coordinates.
    var placesDeepLink: PlacesDeepLink? {
        guard let url = userInfo?[WMFPlacesDeepLinkURLKey] as? URL else {
            return nil
        }
        return PlacesDeepLink(url: url)
    }
}

/// A request from another app to open the Places tab at a location:
///
///     wikipedia://places?lat=52.3676&lon=4.9041
///
/// `lat` and `lon` are decimal degrees with "." as the decimal separator. A link with missing,
/// malformed or out-of-range coordinates is not a `PlacesDeepLink`; it still opens the Places tab
/// as before.
public struct PlacesDeepLink: Equatable, Sendable {
    public let latitude: CLLocationDegrees
    public let longitude: CLLocationDegrees

    public var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    public init?(url: URL) {
        guard url.scheme?.lowercased() == "wikipedia",
              url.host?.lowercased() == "places",
              let queryItems = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems,
              let latitude = Self.degrees(named: "lat", in: queryItems, limit: 90),
              let longitude = Self.degrees(named: "lon", in: queryItems, limit: 180) else {
            return nil
        }
        self.latitude = latitude
        self.longitude = longitude
    }

    private static func degrees(named name: String, in queryItems: [URLQueryItem], limit: Double) -> Double? {
        guard let text = queryItems.first(where: { $0.name == name })?.value,
              let value = Double(text),
              value.isFinite,
              abs(value) <= limit else {
            return nil
        }
        return value
    }
}
