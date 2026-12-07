import XCTest
@testable import LightEngine

final class ShowDocumentTypeTests: XCTestCase {
    func testConstantsAndExtension() {
        XCTAssertEqual(ShowDocumentType.fileExtension, "lightshow")
        XCTAssertEqual(ShowDocumentType.typeIdentifier, "app.lighting.console.show")
        XCTAssertEqual(ShowDocumentType.mimeType, "application/vnd.lighting-show+json")
        XCTAssertEqual(ShowDocumentType.pathExtension("/Shows/Easter.LightShow"), "lightshow")
        XCTAssertEqual(ShowDocumentType.pathExtension("/Shows/.hidden"), "")
        XCTAssertEqual(ShowDocumentType.pathExtension("/dir.json/README"), "")
    }

    func testRecognise() {
        XCTAssertTrue(ShowDocumentType.isShowFile("/Shows/Easter.lightshow"))
        XCTAssertFalse(ShowDocumentType.isShowFile("/Shows/Easter.json"))
        XCTAssertTrue(ShowDocumentType.isLegacyShowFile("Sunday.JSON"))
        XCTAssertFalse(ShowDocumentType.isLegacyShowFile("Sunday.lightkeyproj"))
    }

    func testNamesAndSavePath() {
        XCTAssertEqual(ShowDocumentType.fileName(forTitle: " Easter 12/24: Late "), "Easter 12-24- Late.lightshow")
        XCTAssertEqual(ShowDocumentType.fileName(forTitle: ""), "Untitled.lightshow")
        XCTAssertEqual(ShowDocumentType.savePath(currentPath: "/Shows/Sunday.json"), "/Shows/Sunday.lightshow")
        XCTAssertEqual(ShowDocumentType.savePath(currentPath: "/Shows/Sunday.lightshow"), "/Shows/Sunday.lightshow")
        XCTAssertNil(ShowDocumentType.savePath(currentPath: "/Shows/Sunday.lightkeyproj"))
        XCTAssertNil(ShowDocumentType.savePath(currentPath: nil))
    }
}
