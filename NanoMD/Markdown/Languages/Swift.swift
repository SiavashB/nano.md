nonisolated final class SwiftHighlighter: CodeBlockHighlighter {
    override class var fenceTags: [String] { ["swift"] }

    private static let keywords: Set<Substring> = [
        "Any", "Protocol", "Self", "Type", "_", "actor", "any", "as", "assignment", "associatedtype",
        "associativity", "async", "await", "borrow", "borrowing", "break", "case", "catch", "class",
        "consume", "consuming", "continue", "convenience", "copy", "default", "defer", "deinit", "didSet",
        "discard", "distributed", "do", "dynamic", "each", "else", "enum", "extension", "fallthrough",
        "false", "fileprivate", "final", "for", "func", "get", "guard", "higherThan", "if", "import", "in",
        "indirect", "infix", "init", "inout", "internal", "is", "isolated", "lazy", "left", "let",
        "lowerThan", "macro", "mutate", "mutating", "nil", "none", "nonisolated", "nonmutating",
        "nonsending", "open", "operator", "optional", "override", "package", "postfix", "precedence",
        "precedencegroup", "prefix", "private", "protocol", "public", "repeat", "required", "rethrows",
        "return", "right", "safe", "self", "sending", "set", "some", "static", "struct", "subscript",
        "super", "switch", "throw", "throws", "true", "try", "typealias", "unowned", "unsafe", "var",
        "weak", "where", "while", "willSet", "yield", "yielding"
    ]
    private static let directives: Set<Substring> = [
        "#available", "#colorLiteral", "#column", "#dsohandle", "#else", "#elseif", "#endif", "#error",
        "#externalMacro", "#file", "#fileID", "#fileLiteral", "#filePath", "#function", "#if",
        "#imageLiteral", "#keyPath", "#line", "#selector", "#sourceLocation", "#unavailable", "#warning"
    ]

    override func isKeyword(_ word: Substring) -> Bool {
        Self.keywords.contains(word)
    }

    override func languageToken(depth: Int) -> Kind? {
        if let comment = slashComment(nested: true) { return comment }
        if take("`") { return quoted(until: "`", escape: nil) }
        let hashes = remaining.prefix(while: { $0 == "#" })
        let opener = remaining[hashes.endIndex...]
        guard opener.first == "\"" else {
            if takeDirective(in: Self.directives) { return .keyword }
            if !hashes.isEmpty { remaining = opener }
            return nil
        }
        let multiline = opener.hasPrefix("\"\"\"")
        let delimiter = multiline ? "\"\"\"" : "\""
        remaining = opener.dropFirst(delimiter.count)
        let escape = "\\" + hashes
        let interpolation = Interpolation(prefix: escape + "(", opening: "(", closing: ")")
        return quoted(until: delimiter + hashes, multiline: multiline, escape: escape,
                      interpolations: [interpolation], depth: depth)
    }
}
