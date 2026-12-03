import SwiftUI

struct DocumentHeader: View {
    let displayPath: String
    let font: ReaderFont
    let theme: AppTheme
    let navigation: DocumentNavigation
    var inEditor = false

    private var styledPath: AttributedString {
        let filenameSize: CGFloat = 12
        var path = AttributedString(displayPath)
        path.font = Font(font.font(size: filenameSize))
        if let lastSlash = path.range(of: "/", options: .backwards) {
            path[..<lastSlash.upperBound].font = Font(font.font(size: filenameSize * 0.8))
        }
        return path
    }

    var body: some View {
        ZStack {
            HStack(spacing: 16) {
                Text(styledPath)
                    .truncationMode(.head)
                    .help(displayPath)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(verbatim: "nano.md")
                    .font(Font(font.font(size: 16, weight: font.headingWeight)))
                    .fixedSize()
            }
            .lineLimit(1)
            .padding(.horizontal, 17)
            .padding(.vertical, 8)
            .foregroundStyle(Color(nsColor: theme.headerText))
            .opacity(navigation.findBarView == nil ? 1 : 0)
            .accessibilityHidden(navigation.findBarView != nil)

            if let findBar = navigation.findBarView {
                FindBarView(findBar: findBar) {
                    guard navigation.findBarView === findBar else { return }
                    navigation.performFindAction(.showFindInterface, inEditor: inEditor)
                }
                .frame(height: navigation.findBarHeight)
            }
        }
        .frame(minHeight: 44)
        .background(Color(nsColor: theme.header))
    }
}
