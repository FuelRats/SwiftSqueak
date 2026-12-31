import XCTest

@testable import mechasqueak

final class HelpFlagTests: XCTestCase {
    private func declaration(options: OrderedSet<Character>) -> IRCBotCommandDeclaration {
        IRCBotCommandDeclaration(
            commands: ["create", "addcase"],
            parameters: [],
            options: options,
            category: .board,
            description: "test",
            cooldownOverride: nil)
    }

    func testHelpFlagShowsHelpForCommandsWithoutAnHOption() {
        XCTAssertTrue(requestsHelp(options: ["h"], declaration: declaration(options: ["f", "o"])))
    }

    func testHelpFlagIsAnOptionWhenTheCommandDeclaresIt() {
        XCTAssertFalse(requestsHelp(options: ["h"], declaration: declaration(options: ["f", "o", "h", "l"])))
    }

    func testNoHelpWithoutTheFlag() {
        XCTAssertFalse(requestsHelp(options: ["f"], declaration: declaration(options: ["f"])))
    }
}

final class ShortenTargetTests: XCTestCase {
    func testFragmentIsKept() {
        let text = "https://github.com/FuelRats/SwiftSqueak/blob/main/Sources/x.swift#L236"
        XCTAssertEqual(ShortenURLCommands.shortenTarget(text)?.absoluteString, text)
    }

    func testExistingEscapesAreNotDoubleEncoded() {
        let text = "https://example.com/search?q=hello%20world"
        XCTAssertEqual(ShortenURLCommands.shortenTarget(text)?.absoluteString, text)
    }

    func testSpacesAreEncoded() {
        let url = ShortenURLCommands.shortenTarget("https://example.com/a b")
        XCTAssertEqual(url?.host, "example.com")
        XCTAssertFalse(url?.absoluteString.contains(" ") ?? true)
    }
}
