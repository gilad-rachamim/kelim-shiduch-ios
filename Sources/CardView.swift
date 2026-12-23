import SwiftUI

/// הכרטיס עצמו, בגודל קבוע 1080x1350 – אותו ציור בתצוגה, בתמונה וב-PDF.
struct CardView: View {
    let card: Kartis
    let photo: UIImage?

    static let size = CGSize(width: 1080, height: 1350)
    private var theme: Theme { Theme.all[min(max(card.theme, 0), Theme.all.count - 1)] }

    var body: some View {
        ZStack {
            theme.paper
            RoundedRectangle(cornerRadius: 36).stroke(theme.main, lineWidth: 5).padding(34)
            VStack(spacing: 22) {
                Text("כרטיס שידוכים").font(.system(size: 36, weight: .semibold)).foregroundStyle(theme.main)
                if let photo {
                    Image(uiImage: photo).resizable().scaledToFill()
                        .frame(width: 250, height: 250).clipShape(Circle())
                        .overlay(Circle().stroke(theme.main, lineWidth: 8))
                }
                Text(card.headline).font(.system(size: 82, weight: .heavy, design: .serif))
                    .lineLimit(1).minimumScaleFactor(0.5)
                Rectangle().fill(theme.main).frame(width: 160, height: 5)
                VStack(spacing: 10) {
                    ForEach(card.facts, id: \.0) { row in
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(row.0 + ":").fontWeight(.bold).foregroundStyle(theme.main)
                            Text(row.1).lineLimit(2)
                            Spacer(minLength: 0)
                        }
                        .font(.system(size: 34))
                    }
                }
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(card.texts, id: \.0) { row in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(row.0).font(.system(size: 32, weight: .bold)).foregroundStyle(theme.main)
                            Text(row.1).font(.system(size: 32)).minimumScaleFactor(0.6)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                Spacer(minLength: 0)
                if !card.contact.isEmpty {
                    Text("לפניות: \(card.contact)").font(.system(size: 34, weight: .bold))
                        .foregroundStyle(theme.paper).padding(.horizontal, 34).padding(.vertical, 16)
                        .background(theme.main, in: Capsule()).lineLimit(1).minimumScaleFactor(0.5)
                }
            }
            .padding(.horizontal, 84).padding(.vertical, 72)
            .foregroundStyle(theme.ink)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .environment(\.layoutDirection, .rightToLeft)
        .environment(\.dynamicTypeSize, .large)
    }

    @MainActor
    static func renderer(_ card: Kartis, _ photo: UIImage?) -> ImageRenderer<CardView> {
        let r = ImageRenderer(content: CardView(card: card, photo: photo))
        r.scale = 1
        return r
    }

    /// קבצים לשיתוף: תמונה ו-PDF
    @MainActor
    static func export(_ card: Kartis, _ photo: UIImage?) -> (png: URL, pdf: URL)? {
        let dir = FileManager.default.temporaryDirectory
        let png = dir.appendingPathComponent("kartis-shiduchim.png")
        let pdf = dir.appendingPathComponent("kartis-shiduchim.pdf")
        let r = renderer(card, photo)
        guard let data = r.uiImage?.pngData(), (try? data.write(to: png, options: .atomic)) != nil else { return nil }
        var ok = false
        r.render { size, draw in
            var box = CGRect(origin: .zero, size: size)
            guard let ctx = CGContext(pdf as CFURL, mediaBox: &box, nil) else { return }
            ctx.beginPDFPage(nil)
            draw(ctx)
            ctx.endPDFPage()
            ctx.closePDF()
            ok = true
        }
        return ok ? (png, pdf) : nil
    }
}

/// הכרטיס מוקטן לרוחב המסך
struct CardPreview: View {
    let card: Kartis
    let photo: UIImage?

    var body: some View {
        GeometryReader { geo in
            let scale = min(geo.size.width / CardView.size.width, geo.size.height / CardView.size.height)
            CardView(card: card, photo: photo)
                .scaleEffect(scale)
                .frame(width: geo.size.width, height: geo.size.height)
        }
        .aspectRatio(CardView.size.width / CardView.size.height, contentMode: .fit)
        .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("תצוגה של הכרטיס: \(card.headline)")
        .accessibilityIdentifier("preview")
    }
}
