import Darwin
import SwiftUI

struct DocumentView: View {
    @Binding var document: NanoMDDocument
    @Binding var appearancePreference: String
    private let displayPath: String
    let systemColorScheme: ColorScheme
    let readerFont: ReaderFont
    @State private var mode: Mode
    @State private var isFeedbackHovered = false
    @State private var navigation = DocumentNavigation()
    @State private var editorEntry: EditorEntryRequest?

    private enum Mode: String, CaseIterable {
        case read = "Read"
        case edit = "Edit"

        var iconName: String {
            switch self {
            case .read: "DocumentPreview"
            case .edit: "DocumentEdit"
            }
        }
    }

    // Foundation's current home can point to the app container in a sandbox.
    private static let userHomePrefix: String? = {
        guard let directory = getpwuid(getuid())?.pointee.pw_dir else { return nil }
        return URL(filePath: String(cString: directory), directoryHint: .isDirectory).path(percentEncoded: false)
    }()

    init(document: Binding<NanoMDDocument>, fileURL: URL?,
         appearancePreference: Binding<String>, systemColorScheme: ColorScheme,
         readerFont: ReaderFont = .defaultFont) {
        _document = document
        _appearancePreference = appearancePreference
        displayPath = fileURL.map(Self.displayPath(for:)) ?? "Untitled"
        self.systemColorScheme = systemColorScheme
        self.readerFont = readerFont
        _mode = State(initialValue: fileURL == nil ? .edit : .read)
    }

    private static func displayPath(for url: URL) -> String {
        let path = url.path(percentEncoded: false)
        guard let userHomePrefix, path.hasPrefix(userHomePrefix) else { return path }
        return "~/" + path.dropFirst(userHomePrefix.count)
    }

    private var appearance: AppearanceMode { AppearanceMode(preference: appearancePreference) }
    private var theme: AppTheme { appearance.theme(for: systemColorScheme) }
    private var modeAction: DocumentModeAction {
        DocumentModeAction(title: mode == .read ? "Edit" : "Read") {
            switchMode(to: mode == .read ? .edit : .read)
        }
    }

    private func switchMode(to destination: Mode) {
        guard destination != mode else { return }
        if destination == .edit {
            beginEditing(at: navigation.entryPoint(for: document.source))
        } else {
            navigation.dismissFindInterface(inEditor: true)
            mode = .read
        }
    }

    private func beginEditing(at point: EditorEntryPoint?) {
        guard mode == .read else { return }
        navigation.dismissFindInterface(inEditor: false)
        editorEntry = point.map { EditorEntryRequest(loadIdentity: document.loadIdentity, point: $0) }
        mode = .edit
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            rule
            ZStack {
                // Keep the native editor and its undo targets alive while reading.
                MarkdownEditorView(document: $document, isActive: mode == .edit, theme: theme,
                                   entryRequest: editorEntry, navigation: navigation)
                    .allowsHitTesting(mode == .edit)
                    .accessibilityHidden(mode != .edit)

                if mode == .read {
                    ReaderView(source: document.source, theme: theme, navigation: navigation,
                               font: readerFont) { point in
                        guard navigation.matches(document.source) else { return }
                        beginEditing(at: point)
                    }
                }
            }
            rule
            footer
        }
        .background(Color(nsColor: theme.document))
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Color(nsColor: theme.border), lineWidth: 1))
        .padding(EdgeInsets(top: 2, leading: 12, bottom: 12, trailing: 12))
        .background(Color(nsColor: theme.surrounding))
        .frame(minWidth: 360, minHeight: 240)
        .preferredColorScheme(appearance.colorScheme)
        .tint(Color(nsColor: theme.accent))
        .focusedSceneValue(\.documentModeAction, modeAction)
        .focusedSceneValue(\.documentFindAction, DocumentFindAction { action in
            navigation.performFindAction(action, inEditor: mode == .edit)
        })
        .toolbar(removing: .title)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Picker("Document mode", selection: Binding(get: { mode }, set: { switchMode(to: $0) })) {
                    ForEach(Mode.allCases, id: \.self) { mode in
                        Label(mode.rawValue, image: mode.iconName)
                            .labelStyle(.iconOnly)
                            .help(mode.rawValue)
                            .tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .fixedSize()
            }
            appearanceToolbarItem
        }
    }

    private var header: some View {
        ZStack {
            HStack(spacing: 16) {
                Text("nano.md")
                    .font(Font(readerFont.font(size: 12, weight: readerFont.headingWeight)))
                    .fixedSize()
                Spacer(minLength: 0)
                Text(verbatim: displayPath)
                    .truncationMode(.head)
                    .help(displayPath)
            }
            .font(Font(readerFont.font(size: 12)))
            .lineLimit(1)
            .padding(.horizontal, 17)
            .padding(.vertical, 12)
            .foregroundStyle(Color(nsColor: theme.headerText))
            .opacity(navigation.findBarView == nil ? 1 : 0)
            .accessibilityHidden(navigation.findBarView != nil)

            if let findBar = navigation.findBarView {
                FindBarView(findBar: findBar) {
                    guard navigation.findBarView === findBar else { return }
                    navigation.performFindAction(.showFindInterface, inEditor: mode == .edit)
                }
                .frame(height: navigation.findBarHeight)
            }
        }
        .frame(minHeight: 44)
        .background(Color(nsColor: theme.header))
    }

    private var footer: some View {
        HStack(spacing: 12) {
            modeShortcut
            Spacer(minLength: 0)
            feedbackLink
        }
        .font(Font(readerFont.font(size: 11)))
        .lineLimit(1)
        .foregroundStyle(Color(nsColor: theme.secondary))
        .padding(.horizontal, 17)
        .padding(.vertical, 4)
        .frame(minHeight: 34)
        .background(Color(nsColor: theme.surrounding))
    }

    @ViewBuilder
    private var feedbackLink: some View {
        if let destination = URL(string: "https://nano.thirdeyeds.com/feedback") {
            Link(destination: destination) {
                Text("Feedback")
                    .underline(isFeedbackHovered)
                    .foregroundStyle(Color(nsColor: theme.accent))
                    .padding(.horizontal, 4)
                    .padding(.vertical, 3)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Send feedback")
            .help("Open feedback options in your browser")
            .fixedSize()
            .onHover { isFeedbackHovered = $0 }
        }
    }

    private var modeShortcut: some View {
        Button(action: modeAction.perform) {
            shortcutLabel("^R", title: modeAction.title)
        }
        .accessibilityLabel("Switch to \(modeAction.title) mode")
        .help("Switch to \(modeAction.title) mode (Control+R or Command+R)")
        .font(Font(readerFont.font(size: 12)))
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.disabled)
        .fixedSize()
    }

    private func shortcutLabel(_ key: String, title: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(key)
                .padding(.vertical, 1)
                .foregroundStyle(Color(nsColor: theme.document))
                .background(Color(nsColor: theme.accent))
            Text(title)
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
    }

    @ToolbarContentBuilder
    private var appearanceToolbarItem: some ToolbarContent {
        if #available(macOS 26.0, *) {
            ToolbarItem(placement: .primaryAction) {
                appearanceControl
                    .glassEffect(.regular, in: .capsule)
                    .padding(.trailing, 4)
            }
            .sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .primaryAction) {
                appearanceControl
                    .padding(.trailing, 4)
            }
        }
    }

    private var appearanceControl: some View {
        AppearancePicker(preference: $appearancePreference)
            .labelStyle(.iconOnly)
            .pickerStyle(.segmented)
            .fixedSize()
            .help("Appearance: \(appearance.name)")
    }

    private var rule: some View {
        Color(nsColor: theme.border).frame(height: 1)
    }
}
