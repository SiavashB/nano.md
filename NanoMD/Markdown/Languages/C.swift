nonisolated class CHighlighter: CodeBlockHighlighter {
    override class var fenceTags: [String] { ["c"] }

    private static let keywords: Set<Substring> = [
        "_Alignas", "_Alignof", "_Atomic", "_BitInt", "_Bool", "_Complex", "_Decimal128", "_Decimal32",
        "_Decimal64", "_Generic", "_Imaginary", "_Noreturn", "_Static_assert", "_Thread_local", "alignas",
        "alignof", "auto", "bool", "break", "case", "char", "const", "constexpr", "continue", "default",
        "do", "double", "else", "enum", "extern", "false", "float", "for", "goto", "if", "inline", "int",
        "long", "nullptr", "register", "restrict", "return", "short", "signed", "sizeof", "static",
        "static_assert", "struct", "switch", "thread_local", "true", "typedef", "typeof", "typeof_unqual",
        "union", "unsigned", "void", "volatile", "while"
    ]
    private static let directives: Set<Substring> = [
        "#define", "#elif", "#elifdef", "#elifndef", "#else", "#embed", "#endif", "#error", "#if", "#ifdef",
        "#ifndef", "#include", "#line", "#pragma", "#undef", "#warning"
    ]

    override func isKeyword(_ word: Substring) -> Bool {
        Self.keywords.contains(word)
    }

    override func languageToken(depth: Int) -> Kind? {
        if let comment = slashComment(continuedLines: true) { return comment }
        if takeDirective(in: Self.directives) { return .keyword }
        if let quote = simpleQuote() { return quote }
        if let first = remaining.first, ("0"..."9").contains(first) {
            remaining = remaining.drop(while: Self.isIdentifierCharacter)
            while remaining.first == "'", let next = remaining.dropFirst().first,
                  Self.isIdentifierCharacter(next) {
                remaining = remaining.dropFirst().drop(while: Self.isIdentifierCharacter)
            }
        }
        return nil
    }
}
