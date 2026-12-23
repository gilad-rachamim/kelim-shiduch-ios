import SwiftUI

/// הדרכה ראשונה: הבטחה אחת על כל המסך.
struct GuideView: View {
    let finish: () -> Void
    @State private var page = 0
    private let pages = [
        ("שאלה אחת בכל פעם", "עונים, והכרטיס נבנה מול העיניים. אפשר לדלג על מה שלא רוצים."),
        ("אתם מחליטים כמה לגלות", "יש כרטיס מלא, ויש גרסה לבדיקה ראשונית בלי תמונה ובלי פרטים מזהים."),
        ("הכול נשאר בטלפון", "אין הרשמה ואין מאגר. הכרטיס יוצא מהטלפון רק כשאתם שולחים אותו."),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Spacer()
                Button("דלג", action: finish).tint(.white)
            }
            Spacer()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("\(page + 1)").font(.system(size: 90, weight: .heavy, design: .serif)).foregroundStyle(paper.opacity(0.7))
                    Text(pages[page].0).font(.largeTitle.bold())
                    Text(pages[page].1).font(.title2)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button {
                if page < pages.count - 1 { withAnimation { page += 1 } } else { finish() }
            } label: {
                Text(page < pages.count - 1 ? "הבא" : "מתחילים").font(.title3.bold()).frame(maxWidth: .infinity, minHeight: 48)
                    .foregroundStyle(cocoa)
            }
            .buttonStyle(.borderedProminent).tint(paper)
            .accessibilityIdentifier("start")
        }
        .padding(28)
        .foregroundStyle(.white)
        .background(copper.ignoresSafeArea())
    }
}
