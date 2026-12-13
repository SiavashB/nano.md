nonisolated final class KotlinHighlighter: CodeBlockHighlighter {
    override class var fenceTags: [String] { ["kt", "kts", "kotlin"] }

    private static let keywords: Set<Substring> = [
        "abstract", "actual", "annotation", "as", "break", "by", "catch", "class", "companion", "const",
        "constructor", "context", "continue", "crossinline", "data", "delegate", "do", "dynamic", "else",
        "enum", "expect", "external", "false", "field", "file", "final", "finally", "for", "fun", "get",
        "if", "import", "in", "infix", "init", "inline", "inner", "interface", "internal", "is", "lateinit",
        "noinline", "null", "object", "open", "operator", "out", "override", "package", "param", "private",
        "property", "protected", "public", "receiver", "reified", "return", "sealed", "set", "setparam",
        "super", "suspend", "tailrec", "this", "throw", "true", "try", "typealias", "typeof", "val",
        "value", "var", "vararg", "when", "where", "while"
    ]

    override func isKeyword(_ word: Substring) -> Bool {
        if word == "all" { return source[..<word.startIndex].last == "@" && remaining.first == ":" }
        guard Self.keywords.contains(word) else { return false }
        // Soft keywords are ordinary names in bindings and member access.
        let prefix = source[..<word.startIndex]
        if let last = prefix.lastIndex(where: { !$0.isWhitespace }) {
            if prefix[last] == "." { return false }
            let previous = prefix[...last]
            if previous.hasSuffix("val") || previous.hasSuffix("var") {
                return previous.dropLast(3).last.map(Self.isIdentifierCharacter) == true
            }
        }
        return true
    }

    override func languageToken(depth: Int) -> Kind? {
        if let comment = slashComment(nested: true) { return comment }
        if take("as?") || takeKeyword("!in") || takeKeyword("!is") { return .keyword }
        if take("`") { return quoted(until: "`", escape: nil) }
        let dollars = remaining.prefix(while: { $0 == "$" })
        let opener = remaining[dollars.endIndex...]
        guard opener.first == "\"" else { return simpleQuote() }
        let multiline = opener.hasPrefix("\"\"\"")
        let delimiter = multiline ? "\"\"\"" : "\""
        remaining = opener.dropFirst(delimiter.count)
        let interpolation = dollars.isEmpty ? Self.dollarBraces : Interpolation(
            prefix: String(dollars) + "{", opening: "{", closing: "}"
        )
        let kind = quoted(until: delimiter, multiline: multiline, escape: multiline ? nil : "\\",
                          interpolations: [interpolation], depth: depth)
        if multiline { remaining = remaining.drop(while: { $0 == "\"" }) }
        return kind
    }
}
