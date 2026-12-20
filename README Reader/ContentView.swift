import SwiftUI

struct ContentView: View {
    @Binding var document: MarkdownDocument
    @State private var showEditor = false
    
    var body: some View {
        HSplitView {
            if showEditor {
                editorPane.frame(minWidth: 380, idealWidth: 440, maxHeight: .infinity)
            }
            previewPane.frame(minWidth: 360, maxHeight: .infinity)
        }
        .frame(minWidth: 700, maxWidth: .infinity, minHeight: 560, maxHeight: .infinity)
        .background(SplitWindowSizer(isSplit: showEditor))
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button { showEditor.toggle() } label: {
                    Label(showEditor ? "Hide Editor" : "Show Editor", systemImage: "sidebar.left")
                }
                .help(showEditor ? "Hide Editor" : "Show Editor")
            }
        }
    }
    
    
    private var editorPane: some View {
        VStack(alignment: .leading, spacing: 0) {
            Label("Markdown", systemImage: "square.and.pencil")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            Divider()
            MarkdownEditor(text: $document.text)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(nsColor: .textBackgroundColor))
    }
    
    @ViewBuilder private var previewPane: some View {
        if document.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            ContentUnavailableView("Nothing to Preview", systemImage: "doc.text", description: Text("Open a Markdown file or show the editor to start writing."))
        } else {
            MarkdownPreview(source: document.text)
        }
    }
}

private struct SplitWindowSizer: NSViewRepresentable {
    let isSplit: Bool
    
    final class Coordinator {
        var wasSplit = false
    }
    
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeNSView(context: Context) -> NSView { NSView() }
    
    func updateNSView(_ view: NSView, context: Context) {
        let opening = isSplit && !context.coordinator.wasSplit
        context.coordinator.wasSplit = isSplit
        guard opening else { return }
        DispatchQueue.main.async {
            guard let window = view.window, let screen = window.screen, !window.styleMask.contains(.fullScreen) else { return }
            let visible = screen.visibleFrame
            let targetWidth = min(1200, visible.width)
            guard window.frame.width < targetWidth else { return }
            var frame = window.frame
            frame.size.width = targetWidth
            frame.origin.x = min(max(frame.origin.x, visible.minX), visible.maxX - targetWidth)
            window.setFrame(frame, display: true, animate: true)
        }
    }
}
