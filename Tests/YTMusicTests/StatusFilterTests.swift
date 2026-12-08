import XCTest
@testable import YTMusic

final class StatusFilterTests: XCTestCase {
    func testOrdinaryTitlesPass() {
        let titles = [
            "Bohemian Rhapsody — Queen",
            "Hey Ya! — Outkast",
            "Mr. Brightside — The Killers",
            "505 — Arctic Monkeys",
            "7 Rings — Ariana Grande",
            "1979 — The Smashing Pumpkins",
            "Titanium — David Guetta",
            "Assassin — Muse",
        ]
        for title in titles {
            XCTAssertTrue(StatusFilter.isClean(title), title)
        }
    }

    // Whole-word terms must not fire inside longer, innocent words.
    func testWholeWordsDoNotMatchInsideLongerWords() {
        for title in ["Class", "Cumbia", "Dickens", "Cockpit", "grape", "Essex"] {
            XCTAssertTrue(StatusFilter.isClean(title), title)
        }
    }

    func testBareWordsAreBlocked() {
        for title in ["Sex", "Sexy Back", "WAP", "Kinky Boots", "Nude"] {
            XCTAssertFalse(StatusFilter.isClean(title), title)
        }
    }

    func testSubstringsAreBlockedInsideLongerWords() {
        for title in ["Motherfucker", "Bullshit", "PORNO"] {
            XCTAssertFalse(StatusFilter.isClean(title), title)
        }
    }

    func testPunctuationAndDigitsAroundWordsAreBlocked() {
        for title in ["Sex!", "Sex69", "(Sex)", "sex-tape"] {
            XCTAssertFalse(StatusFilter.isClean(title), title)
        }
    }

    func testLookalikeCharactersAreBlocked() {
        for title in ["S3x!", "A55!", "$ex", "@ss", "F**k You", "Sh*t"] {
            XCTAssertFalse(StatusFilter.isClean(title), title)
        }
    }

    func testCaseAccentsAndWidthAreFolded() {
        for title in ["FUCK", "Fück", "ＳＥＸ"] {
            XCTAssertFalse(StatusFilter.isClean(title), title)
        }
    }

    func testInvisibleCharactersDoNotSplitWords() {
        for title in ["s\u{200B}ex", "f\u{200D}uck", "s\u{200E}e\u{2060}x"] {
            XCTAssertFalse(StatusFilter.isClean(title), title)
        }
    }

    func testGenericStatusIsItselfClean() {
        XCTAssertTrue(StatusFilter.isClean(StatusFilter.genericStatus))
    }
}
