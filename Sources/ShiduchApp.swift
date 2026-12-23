import SwiftUI

let copper = Color(red: 0.54, green: 0.29, blue: 0.15)
let paper = Color(red: 0.98, green: 0.95, blue: 0.90)
let cocoa = Color(red: 0.20, green: 0.13, blue: 0.10)

@main
struct ShiduchApp: App {
    @StateObject private var draft = Draft()
    @AppStorage("seenGuide") private var seenGuide = false

    var body: some Scene {
        WindowGroup {
            BuilderView()
                .fullScreenCover(isPresented: Binding(get: { !seenGuide }, set: { seenGuide = !$0 })) {
                    GuideView { seenGuide = true }.rtlPaper()
                }
                .environmentObject(draft)
                .rtlPaper()
                .task { selftest() }
        }
    }

    /// בענן: מייצר כרטיס לדוגמה כדי לראות שהעברית יוצאת נכון בקובץ
    @MainActor
    private func selftest() {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("-selftest") else { return }
        let out = CardView.export(Kartis.sample, nil)
        if let out {
            let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            try? FileManager.default.removeItem(at: dir.appendingPathComponent("selftest.png"))
            try? FileManager.default.copyItem(at: out.png, to: dir.appendingPathComponent("selftest.png"))
        }
        print(out == nil ? "SELFTEST FAIL" : "SELFTEST PASS")
        #endif
    }
}

extension View {
    func rtlPaper() -> some View {
        environment(\.layoutDirection, .rightToLeft)
            .environment(\.locale, Locale(identifier: "he_IL"))
            .preferredColorScheme(.light)
            .tint(copper)
    }
}
