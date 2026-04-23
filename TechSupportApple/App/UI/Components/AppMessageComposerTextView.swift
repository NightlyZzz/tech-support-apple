import SwiftUI

#if os(macOS)
import AppKit

struct AppMessageComposerTextView: NSViewRepresentable {
    @Binding var text: String
    let isDisabled: Bool
    let onSubmit: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextViewScrollView()
        let textView = ComposerTextView()

        textView.delegate = context.coordinator
        textView.onSubmit = onSubmit
        textView.drawsBackground = false
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isContinuousSpellCheckingEnabled = false
        textView.textContainerInset = NSSize(width: 4, height: 8)
        textView.font = NSFont.systemFont(ofSize: 15)
        textView.string = text
        textView.isEditable = !isDisabled
        textView.textColor = NSColor.white.withAlphaComponent(0.96)
        textView.minSize = NSSize(width: 0, height: AppSpacing.messageComposerMinHeight)
        textView.maxSize = NSSize(
            width: CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.containerSize = NSSize(
            width: CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )

        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.drawsBackground = false
        scrollView.autohidesScrollers = true
        scrollView.documentView = textView

        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let textView = nsView.documentView as? ComposerTextView else {
            return
        }

        if textView.string != text {
            textView.string = text
        }

        textView.isEditable = !isDisabled
        textView.onSubmit = onSubmit
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        @Binding private var text: String

        init(text: Binding<String>) {
            self._text = text
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else {
                return
            }

            text = textView.string
        }
    }
}

private final class ComposerTextView: NSTextView {
    var onSubmit: (() -> Void)?

    override func keyDown(with event: NSEvent) {
        let isReturnKey = event.keyCode == 36 || event.keyCode == 76
        let hasShift = event.modifierFlags.contains(.shift)

        if isReturnKey && !hasShift {
            onSubmit?()
            return
        }

        super.keyDown(with: event)
    }
}

private final class NSTextViewScrollView: NSScrollView {
    override var isFlipped: Bool {
        true
    }
}
#else
struct AppMessageComposerTextView: View {
    @Binding var text: String
    let isDisabled: Bool
    let onSubmit: () -> Void

    var body: some View {
        TextEditor(text: $text)
            .font(AppFonts.body)
            .disabled(isDisabled)
    }
}
#endif
