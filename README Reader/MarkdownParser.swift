import SwiftUI
import Markdown

struct MarkdownPreview: View {
    let source: String
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                blocks(Markdown.Document(parsing: source))
            }
            .frame(maxWidth: 720, alignment: .leading)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 42)
            .padding(.vertical, 48)
        }
        .background(Color(nsColor: .textBackgroundColor))
        .textSelection(.enabled)
        .environment(\.openURL, OpenURLAction { url in
            ["http", "https", "mailto"].contains(url.scheme?.lowercased() ?? "") ? .systemAction : .discarded
        })
    }
    private func blocks(_ node: Markup) -> some View {
        ForEach(Array(node.children.enumerated()), id: \.offset) { _, child in
            block(child)
        }
    }
    
    private func inline(_ node: Markup) -> SwiftUI.Text {
        let markdown = node.children.map { $0.detachedFromParent.format() }.joined()
        let value = (try? AttributedString(markdown: markdown, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))) ?? AttributedString(markdown)
        return SwiftUI.Text(value)
    }
    
    private func block(_ node: Markup) -> AnyView {
        if let heading = node as? Heading {
            let sizes: [CGFloat] = [32, 25, 20, 18, 16, 15]
            let size = sizes[min(max(heading.level, 1), 6) - 1]
            return AnyView(inline(node).font(.system(size: size, weight: .semibold)).tracking(-0.3).padding(.top, heading.level == 1 ? 0 : 10).frame(maxWidth: .infinity, alignment: .leading))
        }
        if node is Paragraph {
            return AnyView(inline(node).font(.system(size: 16)).lineSpacing(5).frame(maxWidth: .infinity, alignment: .leading))
        }
        if let list = node as? OrderedList { return AnyView(listView(list, start: list.startIndex)) }
        if node is UnorderedList { return AnyView(listView(node, start: nil)) }
        if let code = node as? CodeBlock {
            return AnyView(ScrollView(.horizontal) {
                SwiftUI.Text(code.code).font(.system(size: 13, design: .monospaced)).textSelection(.enabled).padding(18).frame(maxWidth: .infinity, alignment: .leading)
            }.background(Color(nsColor: .controlBackgroundColor)).clipShape(RoundedRectangle(cornerRadius: 10)))
        }
        if node is BlockQuote {
            return AnyView(VStack(alignment: .leading, spacing: 12) { blocks(node) }.padding(.leading, 18).padding(.vertical, 4).overlay(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2).fill(Color.accentColor.opacity(0.45)).frame(width: 3)
            })
        }
        if node is ThematicBreak { return AnyView(Divider().padding(.vertical, 6)) }
        if node is Markdown.Table { return AnyView(tableView(node)) }
        if node is HTMLBlock {
            return AnyView(SwiftUI.Text(node.format()).font(.system(size: 13, design: .monospaced)).foregroundStyle(.secondary))
        }
        return AnyView(VStack(alignment: .leading, spacing: 12) { blocks(node) })
    }
    
    private func listView(_ node: Markup, start: UInt?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(node.children.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 10) {
                    Group {
                        if let checkbox = (item as? ListItem)?.checkbox {
                            switch checkbox {
                            case .checked: SwiftUI.Image(systemName: "checkmark.square.fill")
                            case .unchecked: SwiftUI.Image(systemName: "square")
                            }
                        } else {
                            SwiftUI.Text(start.map { "\($0 &+ UInt(index))." } ?? "•")
                        }
                    }.frame(width: 27, alignment: .trailing).foregroundStyle(.secondary).padding(.top, 2)
                    VStack(alignment: .leading, spacing: 8) { blocks(item) }.frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
    
    private func tableView(_ node: Markup) -> some View {
        let groups = Array(node.children)
        let rows = Array(groups.prefix(1)) + groups.dropFirst().flatMap { Array($0.children) }
        return ScrollView(.horizontal) {
            Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    GridRow(alignment: .top) {
                        ForEach(Array(row.children.enumerated()), id: \.offset) { _, cell in
                            inline(cell).font(.system(size: 14, weight: index == 0 ? .semibold : .regular)).padding(.horizontal, 14).padding(.vertical, 10).frame(minWidth: 120, alignment: .leading)
                        }
                    }.background(index == 0 ? Color(nsColor: .controlBackgroundColor) : Color.clear)
                    if index < rows.count - 1 { Divider() }
                }
            }.overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.22))).clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

