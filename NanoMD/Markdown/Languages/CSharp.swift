nonisolated final class CSharpHighlighter: CodeBlockHighlighter {
    override class var fenceTags: [String] { ["c#", "cs", "csharp"] }

    private static let keywords: Set<Substring> = [
        "abstract", "add", "alias", "allows", "and", "args", "as", "ascending", "async", "await", "base",
        "bool", "break", "by", "byte", "case", "catch", "char", "checked", "class", "closed", "const",
        "continue", "decimal", "default", "delegate", "descending", "do", "double", "dynamic", "else",
        "enum", "equals", "event", "explicit", "extension", "extern", "false", "field", "file", "finally",
        "fixed", "float", "for", "foreach", "from", "get", "global", "goto", "group", "if", "implicit",
        "in", "init", "int", "interface", "internal", "into", "is", "join", "let", "lock", "long",
        "managed", "nameof", "namespace", "new", "nint", "not", "notnull", "nuint", "null", "object", "on",
        "operator", "or", "orderby", "out", "override", "params", "partial", "private", "protected",
        "public", "readonly", "record", "ref", "remove", "required", "return", "safe", "sbyte", "scoped",
        "sealed", "select", "set", "short", "sizeof", "stackalloc", "static", "string", "struct", "switch",
        "this", "throw", "true", "try", "typeof", "uint", "ulong", "unchecked", "union", "unmanaged",
        "unsafe", "ushort", "using", "value", "var", "virtual", "void", "volatile", "when", "where",
        "while", "with", "yield"
    ]
    private static let directives: Set<Substring> = [
        "#:include", "#:package", "#:project", "#:property", "#:ref", "#:sdk", "#define", "#elif", "#else",
        "#endif", "#endregion", "#error", "#if", "#line", "#nullable", "#pragma", "#region", "#undef",
        "#warning"
    ]

    override func isKeyword(_ word: Substring) -> Bool {
        source[..<word.startIndex].last != "@" && Self.keywords.contains(word)
    }

    override func languageToken(depth: Int) -> Kind? {
        if let comment = slashComment() { return comment }
        if remaining.startIndex == source.startIndex && take("#!") { return lineComment() }
        if takeDirective(in: Self.directives) { return .keyword }
        if take("$@\"") || take("@$\"") {
            return quoted(until: "\"", multiline: true, escape: nil, doubledDelimiter: true,
                          interpolations: [Self.doubledBraces], depth: depth)
        }
        if take("@\"") {
            return quoted(until: "\"", multiline: true, escape: nil, doubledDelimiter: true)
        }
        let dollars = remaining.prefix(while: { $0 == "$" })
        let opener = remaining[dollars.endIndex...]
        if opener.hasPrefix("\"\"\"") {
            let quotes = opener.prefix(while: { $0 == "\"" })
            let width = quotes.count
            remaining = opener[quotes.endIndex...]
            while !remaining.isEmpty {
                remaining = remaining.drop(while: { $0 != "\"" })
                let closing = remaining.prefix(while: { $0 == "\"" })
                remaining = remaining[closing.endIndex...]
                if closing.count >= width { break }
            }
            return .quotedText
        }
        if take("$\"") {
            return quoted(until: "\"", interpolations: [Self.doubledBraces], depth: depth)
        }
        return simpleQuote()
    }
}
