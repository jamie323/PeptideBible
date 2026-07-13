import XCTest
@testable import PeptideBible

final class AppLaunchRouteTests: XCTestCase {
    func testDefaultsToStandardLaunchWhenNoScreenshotArgumentProvided() {
        XCTAssertNil(AppLaunchRoute.from(arguments: ["PeptideBible"]))
    }

    func testParsesKnownTabRoute() {
        XCTAssertEqual(
            AppLaunchRoute.from(arguments: ["PeptideBible", "--screenshot-route", "journey"]),
            .journey
        )
        XCTAssertEqual(
            AppLaunchRoute.from(arguments: ["PeptideBible", "--screenshot-route", "goals"]),
            .goals
        )
        XCTAssertEqual(
            AppLaunchRoute.from(arguments: ["PeptideBible", "--screenshot-route", "learn"]),
            .learn
        )
    }

    func testLegacyGoalsRouteOpensDexTab() {
        XCTAssertEqual(AppLaunchRoute.goals.tab, .peptideDex)
    }

    func testParsesDetailAndPaywallRoutes() {
        XCTAssertEqual(
            AppLaunchRoute.from(arguments: ["PeptideBible", "--screenshot-route", "detail"]),
            .detail
        )
        XCTAssertEqual(
            AppLaunchRoute.from(arguments: ["PeptideBible", "--screenshot-route", "paywall"]),
            .paywall
        )
    }

    func testParsesMyStackRoute() {
        XCTAssertEqual(
            AppLaunchRoute.from(arguments: ["PeptideBible", "--screenshot-route", "myStack"]),
            .myStack
        )
    }

    func testParsesOnboardingAndNewsRoutes() {
        XCTAssertEqual(
            AppLaunchRoute.from(arguments: ["PeptideBible", "--screenshot-route", "onboardingWelcome"]),
            .onboardingWelcome
        )
        XCTAssertEqual(
            AppLaunchRoute.from(arguments: ["PeptideBible", "--screenshot-route", "onboardingGetStarted"]),
            .onboardingGetStarted
        )
        XCTAssertEqual(
            AppLaunchRoute.from(arguments: ["PeptideBible", "--screenshot-route", "news"]),
            .news
        )
    }

}
