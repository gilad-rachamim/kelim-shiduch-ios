import XCTest
@testable import Shiduch

final class ShiduchTests: XCTestCase {
    func testStoreRequirements() {
        let info = Bundle.main.infoDictionary ?? [:]
        XCTAssertFalse((info["CFBundleDisplayName"] as? String ?? "").isEmpty)
        // אפל דוחה העלאה בלי ארבעת הכיוונים
        XCTAssertEqual((info["UISupportedInterfaceOrientations"] as? [String])?.count, 4)
    }

    func testDiscreetHidesDetails() {
        let d = Kartis.sample.discreet()
        XCTAssertEqual(d.name, "נ׳")
        XCTAssertEqual(d.contact, "")
        XCTAssertEqual(d.city, "")
        XCTAssertEqual(d.family, "")
        XCTAssertEqual(d.about, Kartis.sample.about)
    }

    func testAdultsOnly() {
        var k = Kartis()
        XCTAssertTrue(k.isAdult)
        k.age = "17"; XCTAssertFalse(k.isAdult)
        k.age = "18"; XCTAssertTrue(k.isAdult)
    }

    @MainActor func testExportMakesImageAndPDF() throws {
        let out = try XCTUnwrap(CardView.export(Kartis.sample, nil))
        XCTAssertEqual(UIImage(contentsOfFile: out.png.path)?.size, CardView.size)
        let pdf = try Data(contentsOf: out.pdf)
        XCTAssertEqual(String(decoding: pdf.prefix(4), as: UTF8.self), "%PDF")
    }
}
