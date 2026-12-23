import SwiftUI

/// הכרטיס המוכן: צבע, כמה לגלות, ושיתוף.
struct FinishView: View {
    @EnvironmentObject var draft: Draft
    @Environment(\.dismiss) private var dismiss
    @State private var discreet = false
    @State private var files: (png: URL, pdf: URL)? = nil

    private var shown: Kartis {
        let card = draft.card.isEmpty ? Kartis.sample : draft.card
        return discreet ? card.discreet() : card
    }
    private var photo: UIImage? { discreet ? nil : draft.photo }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    CardPreview(card: shown, photo: photo)
                    Picker("כמה לגלות", selection: $discreet) {
                        Text("כרטיס מלא").tag(false)
                        Text("לבדיקה ראשונית").tag(true)
                    }
                    .pickerStyle(.segmented)
                    Text(discreet ? "אות ראשונה בלבד, בלי תמונה, עיר, משפחה ודרך פנייה." : "כל מה שמילאתם.")
                        .font(.callout)
                    HStack(spacing: 14) {
                        ForEach(Theme.all.indices, id: \.self) { i in
                            Button { draft.card.theme = i } label: {
                                Circle().fill(Theme.all[i].main).frame(width: 44, height: 44)
                                    .overlay(Circle().stroke(cocoa, lineWidth: draft.card.theme == i ? 4 : 0).padding(-5))
                            }
                            .accessibilityLabel("צבע \(Theme.all[i].name)")
                        }
                    }
                    .padding(.vertical, 6)
                    if !draft.card.isAdult {
                        Text("הכרטיס מיועד לבני 18 ומעלה, לכן אין שיתוף.").foregroundStyle(.red)
                    } else if draft.card.isEmpty {
                        Text("זו דוגמה. ממלאים את השאלות ואז אפשר לשתף.")
                    } else if let files {
                        ShareLink(item: files.png) {
                            Label("שליחה כתמונה", systemImage: "photo").font(.title3.bold()).frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("shareImage")
                        ShareLink(item: files.pdf) {
                            Label("שליחה או הדפסה כ-PDF", systemImage: "doc.richtext").frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.bordered)
                    }
                    Text("הכרטיס נשאר בטלפון ונשלח רק כשאתם שולחים. מיזם הכלים של גילעד רחמים, בחינם ובלי הרשמה.")
                        .font(.footnote).multilineTextAlignment(.center)
                }
                .padding(20)
                .foregroundStyle(cocoa)
            }
            .background(paper.ignoresSafeArea())
            .navigationTitle("הכרטיס שלי")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("סגור") { dismiss() } } }
            .onAppear(perform: export)
            .onChange(of: discreet) { _, _ in export() }
            .onChange(of: draft.card.theme) { _, _ in export() }
        }
    }

    private func export() {
        files = CardView.export(shown, photo)
    }
}
