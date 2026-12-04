import Foundation
import Testing
import WMF

struct PlacesDeepLinkTests {

    // MARK: - Parsing

    @Test
    func parsesLatitudeAndLongitude() throws {
        let link = try #require(PlacesDeepLink(url: URL(string: "wikipedia://places?lat=52.3676&lon=4.9041")!))
        #expect(link.latitude == 52.3676)
        #expect(link.longitude == 4.9041)
        #expect(link.coordinate.latitude == 52.3676)
        #expect(link.coordinate.longitude == 4.9041)
    }

    @Test(arguments: [
        "wikipedia://places?lat=-90&lon=-180",
        "wikipedia://places?lat=90&lon=180",
        "wikipedia://places?lon=4.9&lat=52.3",
        "wikipedia://places?lat=52.3&lon=4.9&source=places_app",
        "WIKIPEDIA://PLACES?lat=52.3&lon=4.9",
    ])
    func acceptsValidLinks(_ urlString: String) {
        #expect(PlacesDeepLink(url: URL(string: urlString)!) != nil)
    }

    @Test(arguments: [
        "wikipedia://places",
        "wikipedia://places?lat=52.3",
        "wikipedia://places?lon=4.9",
        "wikipedia://places?lat=&lon=4.9",
        "wikipedia://places?lat=abc&lon=4.9",
        "wikipedia://places?lat=52,3&lon=4,9",
        "wikipedia://places?lat=90.1&lon=4.9",
        "wikipedia://places?lat=-90.1&lon=4.9",
        "wikipedia://places?lat=52.3&lon=180.1",
        "wikipedia://places?lat=52.3&lon=-180.1",
        "wikipedia://places?lat=nan&lon=4.9",
        "wikipedia://places?lat=52.3&lon=inf",
        "wikipedia://explore?lat=52.3&lon=4.9",
        "https://places?lat=52.3&lon=4.9",
    ])
    func rejectsInvalidLinks(_ urlString: String) {
        #expect(PlacesDeepLink(url: URL(string: urlString)!) == nil)
    }

    // MARK: - User activity

    @Test
    func placesActivityCarriesRequestedLocation() throws {
        let url = URL(string: "wikipedia://places?lat=52.3676&lon=4.9041")!
        let activity = try #require(NSUserActivity.wmf_activity(forWikipediaScheme: url))

        #expect(activity.wmf_type() == .places)
        #expect(activity.placesDeepLink == PlacesDeepLink(url: url))
        #expect(activity.shouldSkipOnboarding)
    }

    @Test
    func placesActivityWithoutCoordinatesKeepsDefaultBehavior() throws {
        let activity = try #require(NSUserActivity.wmf_activity(forWikipediaScheme: URL(string: "wikipedia://places")!))

        #expect(activity.wmf_type() == .places)
        #expect(activity.placesDeepLink == nil)
        #expect(!activity.shouldSkipOnboarding)
    }

    @Test
    func otherActivitiesHaveNoRequestedLocation() throws {
        let activity = try #require(NSUserActivity.wmf_activity(forWikipediaScheme: URL(string: "wikipedia://explore")!))

        #expect(activity.placesDeepLink == nil)
        #expect(!activity.shouldSkipOnboarding)
    }
}
