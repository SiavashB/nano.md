nonisolated final class PythonHighlighter: CodeBlockHighlighter {
    override class var fenceTags: [String] { ["py", "python", "python3"] }

    private static let keywords: Set<Substring> = [
        "False", "None", "True", "and", "as", "assert", "async", "await", "break", "class", "continue",
        "def", "del", "elif", "else", "except", "finally", "for", "from", "global", "if", "import", "in",
        "is", "lambda", "nonlocal", "not", "or", "pass", "raise", "return", "try", "while", "with", "yield"
    ]

    private var inCasePattern = false

    override func isKeyword(_ word: Substring) -> Bool {
        switch word {
        case "_":
            return inCasePattern
        case "match", "case", "type", "lazy":
            let before = source[..<word.startIndex].last { !$0.isWhitespace || $0.isNewline }
            guard before == nil || before?.isNewline == true || before == ";" else { return false }
            let tail = remaining.drop { $0.isWhitespace && !$0.isNewline }
            let next = tail.prefix(while: Self.isIdentifierCharacter)
            switch word {
            case "lazy":
                return next == "import" || next == "from"
            case "type":
                guard !next.isEmpty else { return false }
                let delimiter = tail[next.endIndex...].first { !$0.isWhitespace || $0.isNewline }
                return delimiter == "=" || delimiter == "["
            default:
                guard let first = tail.first, !first.isNewline, !"=:#.".contains(first) else { return false }
                if first == "(" && !tail.prefix(while: { !$0.isNewline }).contains(":") { return false }
                inCasePattern = word == "case"
                return true
            }
        default:
            if word == "if" { inCasePattern = false }
            return Self.keywords.contains(word)
        }
    }

    override func languageToken(depth: Int) -> Kind? {
        if remaining.first == ":" || remaining.first?.isNewline == true { inCasePattern = false }
        if take("#") { return lineComment() }
        let prefix = remaining.prefix(2).prefix(while: { "fFtTrRuUbB".contains($0) })
        let opener = remaining[prefix.endIndex...]
        guard let first = opener.first, first == "'" || first == "\"" else { return nil }
        let normalized = prefix.lowercased()
        switch normalized {
        case "", "f", "fr", "rf", "t", "tr", "rt", "r", "u", "b", "br", "rb": break
        default: return nil
        }
        let multiline = opener.starts(with: repeatElement(first, count: 3))
        let delimiter = String(repeating: String(first), count: multiline ? 3 : 1)
        remaining = opener.dropFirst(delimiter.count)
        let interpolated = normalized.contains("f") || normalized.contains("t")
        return quoted(until: delimiter, multiline: multiline,
                      interpolations: interpolated ? [Self.doubledBraces] : [], depth: depth)
    }
}
