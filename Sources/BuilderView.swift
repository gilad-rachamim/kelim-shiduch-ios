import SwiftUI
import PhotosUI

/// שאלה אחת בכל פעם, והכרטיס נבנה לנגד העיניים.
struct BuilderView: View {
    @EnvironmentObject var draft: Draft
    @AppStorage("seenGuide") private var seenGuide = false
    @State private var step = 0
    @State private var pick: PhotosPickerItem? = nil
    @State private var finishing = false
    @State private var confirmErase = false
    @FocusState private var typing: Bool

    private static let titles = ["מי בכרטיס?", "מה השם הפרטי?", "מה הגיל?", "איפה גרים?", "מה הגובה? (לא חובה)", "מצב משפחתי",
                                 "אורח חיים (לא חובה)", "במה עוסקים או לומדים?", "כמה מילים על המשפחה (לא חובה)", "קצת עליי",
                                 "את מי מחפשים?", "טווח גילאים (לא חובה)", "לאן לפנות? (לא חובה)", "תמונה (לא חובה)"]
    private var last: Int { Self.titles.count - 1 }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if !typing {
                    CardPreview(card: draft.card.isEmpty ? Kartis.sample : draft.card, photo: draft.photo)
                        .padding(.horizontal, 20).padding(.vertical, 8)
                        .overlay(alignment: .top) {
                            if draft.card.isEmpty {
                                Text("דוגמה").font(.headline).padding(.horizontal, 14).padding(.vertical, 5)
                                    .background(cocoa, in: Capsule()).foregroundStyle(.white)
                            }
                        }
                }
                ProgressView(value: Double(step + 1), total: Double(Self.titles.count))
                    .padding(.horizontal, 20)
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(Self.titles[step]).font(.title2.bold()).accessibilityIdentifier("question")
                        question
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                }
                .frame(minHeight: 150, maxHeight: typing ? .infinity : 250)
                HStack(spacing: 12) {
                    Button { move(-1) } label: { Text("חזרה").frame(maxWidth: .infinity, minHeight: 36) }
                        .buttonStyle(.bordered)
                        .disabled(step == 0)
                    Button { step == last ? finish() : move(1) } label: {
                        Text(step == last ? "לכרטיס המוכן" : "הלאה").bold().lineLimit(1).minimumScaleFactor(0.5).frame(maxWidth: .infinity, minHeight: 36)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("next")
                }
                .padding(.horizontal, 20).padding(.bottom, 10)
            }
            .foregroundStyle(cocoa)
            .background(paper.ignoresSafeArea())
            .navigationTitle("כרטיס שידוכים")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Button("לכרטיס המוכן") { finish() }
                        Button("איך זה עובד") { seenGuide = false }
                        Link("כתבו לנו", destination: URL(string: "mailto:info@hakelim.com")!)
                        Link("פרטיות", destination: URL(string: "https://hakelim.com/kelim/pratiut/")!)
                        Button("למחוק ולהתחיל מחדש", role: .destructive) { confirmErase = true }
                    } label: { Image(systemName: "ellipsis.circle") }
                        .accessibilityLabel("עוד")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("סגירת המקלדת") { typing = false }
                }
            }
            .confirmationDialog("למחוק את כל הכרטיס? אי אפשר לשחזר.", isPresented: $confirmErase, titleVisibility: .visible) {
                Button("מחיקה", role: .destructive) { draft.erase(); step = 0 }
            }
            .sheet(isPresented: $finishing) { FinishView().rtlPaper() }
            .onChange(of: pick) { _, new in
                guard let new else { return }
                Task { @MainActor in
                    draft.setPhoto(try? await new.loadTransferable(type: Data.self))
                    pick = nil
                }
            }
        }
    }

    private func move(_ d: Int) {
        typing = false
        step = min(max(step + d, 0), last)
    }

    private func finish() {
        typing = false
        finishing = true
    }

    @ViewBuilder private var question: some View {
        switch step {
        case 0:
            Picker("מי בכרטיס", selection: $draft.card.female) {
                Text("גבר").tag(false)
                Text("אישה").tag(true)
            }
            .pickerStyle(.segmented)
        case 1: field("שם פרטי", $draft.card.name, 24)
        case 2:
            field("18 ומעלה", $draft.card.age, 2).keyboardType(.numberPad)
            if !draft.card.isAdult { Text("הכרטיס מיועד לבני 18 ומעלה.").foregroundStyle(.red) }
        case 3:
            field("עיר או יישוב", $draft.card.city, 30)
            chips(["צפון", "חיפה והקריות", "שרון", "מרכז", "ירושלים והסביבה", "יהודה ושומרון", "שפלה", "דרום", "חו״ל"], $draft.card.area)
        case 4: field("למשל 1.70", $draft.card.height, 8).keyboardType(.decimalPad)
        case 5: chips(draft.card.female ? ["רווקה", "גרושה", "אלמנה"] : ["רווק", "גרוש", "אלמן"], $draft.card.status)
        case 6:
            chips(["דתי לאומי", "חרדי", "מסורתי", "חילוני", "בדרך שלי"], $draft.card.life)
            field("או במילים שלכם", $draft.card.life, 30)
        case 7: field("עבודה, לימודים, שירות", $draft.card.work, 80)
        case 8: field("מאיפה, כמה אחים, איזה בית", $draft.card.family, 100)
        case 9:
            field("כמה שורות בכנות", $draft.card.about, 240)
            ideas(aboutIdeas, $draft.card.about)
        case 10:
            field("מה חשוב לכם", $draft.card.want, 240)
            ideas(wantIdeas, $draft.card.want)
        case 11: field("למשל 24–30", $draft.card.ages, 12)
        case 12: field("שדכן, בן משפחה או טלפון", $draft.card.contact, 60)
        default:
            PhotosPicker(selection: $pick, matching: .images) {
                Label(draft.photo == nil ? "לבחור תמונה" : "להחליף תמונה", systemImage: "person.crop.circle")
                    .font(.title3)
            }
            .buttonStyle(.bordered)
            if draft.photo != nil { Button("להסיר את התמונה", role: .destructive) { draft.setPhoto(nil) } }
        }
    }

    private func field(_ hint: String, _ text: Binding<String>, _ max: Int) -> some View {
        TextField(hint, text: Binding(get: { text.wrappedValue }, set: { text.wrappedValue = String($0.prefix(max)) }),
                  axis: .vertical)
            .lineLimit(1...5)
            .font(.title3)
            .textFieldStyle(.roundedBorder)
            .focused($typing)
            .accessibilityIdentifier("field")
    }

    private func chips(_ options: [String], _ value: Binding<String>) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 8) {
            ForEach(options, id: \.self) { o in
                Button { value.wrappedValue = value.wrappedValue == o ? "" : o } label: {
                    Text(o).frame(maxWidth: .infinity, minHeight: 34)
                        .background(value.wrappedValue == o ? copper : .white, in: Capsule())
                        .foregroundStyle(value.wrappedValue == o ? .white : cocoa)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(value.wrappedValue == o ? .isSelected : [])
            }
        }
    }

    private func ideas(_ list: [String], _ value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("צריכים רעיון?").font(.headline)
            ForEach(list, id: \.self) { t in
                Button { value.wrappedValue = t } label: {
                    Text(t).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10).background(.white, in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var aboutIdeas: [String] {
        draft.card.female
            ? ["אני אדם רגוע וחם, אוהבת משפחה, טבע ושיחה טובה. אכפת לי מאנשים ואני אוהבת לעזור.",
               "אנרגטית ושמחה, עם הרבה סקרנות. אוהבת ללמוד, לטייל ולצחוק, ורצינית כשצריך."]
            : ["אני אדם רגוע וחם, אוהב משפחה, טבע ושיחה טובה. אכפת לי מאנשים ואני אוהב לעזור.",
               "אנרגטי ושמח, עם הרבה סקרנות. אוהב ללמוד, לטייל ולצחוק, ורציני כשצריך."]
    }

    private var wantIdeas: [String] {
        draft.card.female
            ? ["מחפשת בן זוג עם לב טוב ושמחת חיים, שרוצה לבנות בית של כבוד ואהבה.",
               "חשוב לי תקשורת פתוחה, ערכים דומים ורצון אמיתי להתחתן."]
            : ["מחפש בת זוג עם לב טוב ושמחת חיים, שרוצה לבנות בית של כבוד ואהבה.",
               "חשוב לי תקשורת פתוחה, ערכים דומים ורצון אמיתי להתחתן."]
    }
}
