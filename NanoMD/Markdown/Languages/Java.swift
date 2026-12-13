nonisolated final class JavaHighlighter: CodeBlockHighlighter {
    override class var fenceTags: [String] { ["java"] }

    private static let keywords: Set<Substring> = [
        "_", "abstract", "assert", "boolean", "break", "byte", "case", "catch", "char", "class", "const",
        "continue", "default", "do", "double", "else", "enum", "exports", "extends", "false", "final",
        "finally", "float", "for", "goto", "if", "implements", "import", "instanceof", "int", "interface",
        "long", "module", "native", "new", "null", "open", "opens", "package", "permits", "private",
        "protected", "provides", "public", "record", "requires", "return", "sealed", "short", "static",
        "strictfp", "super", "switch", "synchronized", "this", "throw", "throws", "to", "transient",
        "transitive", "true", "try", "uses", "var", "void", "volatile", "when", "while", "with", "yield"
    ]

    override func isKeyword(_ word: Substring) -> Bool {
        if word == "var" {
            let next = remaining.first { !$0.isWhitespace }
            return next.map(Self.isIdentifierCharacter) ?? true
        }
        return Self.keywords.contains(word)
    }

    override func languageToken(depth: Int) -> Kind? {
        if let comment = slashComment() { return comment }
        if takeKeyword("non-sealed") { return .keyword }
        if take("\"\"\"") { return quoted(until: "\"\"\"", multiline: true) }
        return simpleQuote()
    }
}
