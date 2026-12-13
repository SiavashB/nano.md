import AppKit
import SwiftUI

struct MarkdownTextView: NSViewRepresentable {
    let text: NSAttributedString
    let source: String
    let theme: AppTheme
    let navigation: DocumentNavigation
    let onEdit: (EditorEntryPoint) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = DocumentScrollView(navigation: navigation)

        // Native text tables use the TextKit 1 layout path.
        let textView = ReaderTextView(usingTextLayoutManager: false)
        textView.textContainer?.replaceLayoutManager(ReaderLayoutManager())
        textView.delegate = context.coordinator
        textView.isEditable = false
        textView.isSelectable = true
        textView.isRichText = true
        textView.importsGraphics = false
        textView.allowsUndo = false
        textView.isAutomaticLinkDetectionEnabled = false
        textView.isAutomaticDataDetectionEnabled = false
        textView.textContainerInset = NSSize(width: 30, height: 14)
        NativeTextViewConfiguration.apply(to: textView, in: scrollView)
        textView.setAccessibilityLabel(String(localized: "Markdown document"))
        textView.textStorage?.setAttributedString(text)
        textView.sourceSnapshot = source
        textView.onEdit = onEdit
        textView.enableForceClick()
        textView.setAccessibilityHelp(String(localized: "Select text, then switch to Edit to edit there. Force-click text to edit at that location."))
        navigation.reader = textView
        context.coordinator.displayedText = text
        scrollView.documentView = textView
        theme.apply(to: scrollView)
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        theme.apply(to: scrollView)
        guard let textView = scrollView.documentView as? ReaderTextView else { return }
        textView.sourceSnapshot = source
        textView.onEdit = onEdit
        navigation.reader = textView
        guard context.coordinator.displayedText !== text else { return }
        let retainsPosition = textView.string.utf8.elementsEqual(text.string.utf8)
        let selection = textView.selectedRanges
        let origin = scrollView.contentView.bounds.origin
        textView.textStorage?.setAttributedString(text)
        if retainsPosition {
            textView.selectedRanges = selection
            if let container = textView.textContainer {
                textView.layoutManager?.ensureLayout(for: container)
            }
            scrollView.contentView.scroll(to: origin)
            scrollView.reflectScrolledClipView(scrollView.contentView)
        }
        context.coordinator.displayedText = text
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var displayedText: NSAttributedString?

        func textView(_ textView: NSTextView, clickedOnLink link: Any, at charIndex: Int) -> Bool {
            guard (textView as? ReaderInteractionTextView)?.handledForceClick != true else { return true }
            let destination = (link as? URL)?.absoluteString ?? (link as? String)
            if let destination, let url = ReaderLinkPolicy.allowedURL(destination) {
                NSWorkspace.shared.open(url)
            }
            // Always consume the event so AppKit cannot open a rejected URL itself.
            return true
        }
    }
}

private final class ReaderTextView: ReaderInteractionTextView {
    override func draw(_ dirtyRect: NSRect) {
        // Block bounds must be final before the view draws its background.
        if let textContainer {
            layoutManager?.ensureLayout(for: textContainer)
        }
        super.draw(dirtyRect)
    }

    override func drawBackground(in rect: NSRect) {
        super.drawBackground(in: rect)
        guard let storage = textStorage, let layoutManager else { return }
        let origin = textContainerOrigin
        var drawnBlocks = Set<ObjectIdentifier>()

        // A partial repaint can cross a border without touching any text.
        // Use the whole block's frame even when only its padding needs repainting.
        storage.enumerateAttribute(.paragraphStyle, in: NSRange(location: 0, length: storage.length)) {
            value, range, _ in
            guard let paragraph = value as? NSParagraphStyle else { return }
            for block in paragraph.textBlocks {
                guard drawnBlocks.insert(ObjectIdentifier(block)).inserted else { continue }
                let glyphs = layoutManager.glyphRange(forCharacterRange: range, actualCharacterRange: nil)
                guard glyphs.length > 0 else { continue }
                var blockGlyphs = NSRange()
                let bounds = layoutManager.boundsRect(for: block, at: glyphs.location, effectiveRange: &blockGlyphs)
                let frame = bounds.offsetBy(dx: origin.x, dy: origin.y)
                guard !frame.isEmpty, frame.intersects(rect), needsToDraw(frame) else { continue }
                if let code = block as? ReaderCodeBlock {
                    code.drawCompleteBackground(withFrame: frame)
                } else if let cell = block as? ReaderTableCell {
                    let characters = layoutManager.characterRange(forGlyphRange: blockGlyphs, actualGlyphRange: nil)
                    cell.drawCompleteBackground(withFrame: frame, in: self, characterRange: characters,
                                                layoutManager: layoutManager)
                }
            }
        }
    }
}
