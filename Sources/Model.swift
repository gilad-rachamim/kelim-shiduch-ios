import SwiftUI

/// אותן שאלות כמו בבונה הכרטיס באתר (hakelim.com/kelim/shiduchim/kartis/)
struct Kartis: Codable, Equatable {
    var female = false
    var name = ""
    var age = ""
    var city = ""
    var area = ""
    var height = ""
    var status = ""
    var life = ""
    var work = ""
    var family = ""
    var about = ""
    var want = ""
    var ages = ""
    var contact = ""
    var theme = 0

    /// גרסה לבדיקה ראשונית: אות ראשונה בלבד, בלי תמונה ובלי דרך פנייה
    func discreet() -> Kartis {
        var k = self
        if let first = name.trimmingCharacters(in: .whitespaces).first { k.name = "\(first)׳" }
        k.city = ""
        k.family = ""
        k.contact = ""
        return k
    }

    var headline: String {
        [name, age].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    var facts: [(String, String)] {
        [("מגורים", [city, area].filter { !$0.isEmpty }.joined(separator: " · ")),
         ("גובה", height), ("מצב משפחתי", status), ("אורח חיים", life), ("עיסוק", work)]
            .filter { !$0.1.isEmpty }
    }

    var texts: [(String, String)] {
        [("המשפחה", family), (female ? "קצת עליי" : "קצת עליי", about), ("את מי מחפשים", want), ("טווח גילאים", ages)]
            .filter { !$0.1.isEmpty }
    }

    var isAdult: Bool { age.isEmpty || (Int(age) ?? 0) >= 18 }
    var isEmpty: Bool { name.isEmpty && about.isEmpty && age.isEmpty }

    static let sample = Kartis(female: true, name: "נועה", age: "26", city: "מודיעין", area: "מרכז", height: "1.65", status: "רווקה",
                               life: "דתי לאומי", work: "מרפאה בעיסוק", family: "הבת השנייה מארבעה, בית שמח ופתוח",
                               about: "אני אדם חם ושמח, אוהבת אנשים, טיולים ומוזיקה. חשוב לי לגדול ולתת.",
                               want: "מחפשת בן זוג עם לב טוב, ישרות ושמחת חיים, שרוצה לבנות בית אמיתי.", ages: "25–31", contact: "דרך השדכנית, רחל")
}

struct Theme {
    let name: String
    let paper: Color
    let main: Color
    let ink: Color

    private static func rgb(_ v: Int) -> Color {
        Color(red: Double((v >> 16) & 255) / 255, green: Double((v >> 8) & 255) / 255, blue: Double(v & 255) / 255)
    }

    static let all = [
        Theme(name: "שוקולד ונחושת", paper: rgb(0xFBF4E8), main: rgb(0x8A4B25), ink: rgb(0x33211A)),
        Theme(name: "תכלת", paper: rgb(0xEEF6FF), main: rgb(0x1F63B5), ink: rgb(0x17253A)),
        Theme(name: "מנטה", paper: rgb(0xEFFBF5), main: rgb(0x127A5C), ink: rgb(0x143029)),
        Theme(name: "לבנדר", paper: rgb(0xF6F2FF), main: rgb(0x6A44B8), ink: rgb(0x2A2140)),
        Theme(name: "קורל", paper: rgb(0xFFF1EC), main: rgb(0xB83227), ink: rgb(0x33211F)),
    ]
}

/// הכרטיס נשמר בטלפון בלבד
@MainActor
final class Draft: ObservableObject {
    @Published var card = Kartis() { didSet { write() } }
    @Published var photo: UIImage? = nil

    nonisolated private static var root: URL { FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0] }
    private let file = Draft.root.appendingPathComponent("kartis.json")
    private let photoFile = Draft.root.appendingPathComponent("photo.jpg")

    init() {
        #if DEBUG
        if ProcessInfo.processInfo.environment["UITEST_RESET"] != nil {
            try? FileManager.default.removeItem(at: file)
            try? FileManager.default.removeItem(at: photoFile)
        }
        #endif
        if let data = try? Data(contentsOf: file), let saved = try? JSONDecoder().decode(Kartis.self, from: data) { card = saved }
        photo = UIImage(contentsOfFile: photoFile.path)
    }

    private func write() {
        if let data = try? JSONEncoder().encode(card) { try? data.write(to: file, options: [.atomic, .completeFileProtection]) }
    }

    func setPhoto(_ data: Data?) {
        guard let data, let image = UIImage(data: data) else {
            photo = nil
            try? FileManager.default.removeItem(at: photoFile)
            return
        }
        let scale = min(1, 900 / max(image.size.width, image.size.height))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let small = UIGraphicsImageRenderer(size: size, format: format).image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        photo = small
        try? small.jpegData(compressionQuality: 0.85)?.write(to: photoFile, options: [.atomic, .completeFileProtection])
    }

    func erase() {
        card = Kartis()
        setPhoto(nil)
    }
}
