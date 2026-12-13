import Foundation

nonisolated final class CPlusPlusHighlighter: CHighlighter {
    override class var fenceTags: [String] { ["c++", "cpp", "cxx"] }

    private static let keywords: Set<Substring> = [
        "alignas", "alignof", "and", "and_eq", "asm", "auto", "bitand", "bitor", "bool", "break", "case",
        "catch", "char", "char16_t", "char32_t", "char8_t", "class", "co_await", "co_return", "co_yield",
        "compl", "concept", "const", "const_cast", "consteval", "constexpr", "constinit", "continue",
        "contract_assert", "decltype", "default", "delete", "do", "double", "dynamic_cast", "else", "enum",
        "explicit", "export", "extern", "false", "final", "float", "for", "friend", "goto", "if", "import",
        "inline", "int", "long", "module", "mutable", "namespace", "new", "noexcept", "not", "not_eq",
        "nullptr", "operator", "or", "or_eq", "override", "private", "protected", "public", "register",
        "reinterpret_cast", "requires", "return", "short", "signed", "sizeof", "static", "static_assert",
        "static_cast", "struct", "switch", "template", "this", "thread_local", "throw", "true", "try",
        "typedef", "typeid", "typename", "union", "unsigned", "using", "virtual", "void", "volatile",
        "wchar_t", "while", "xor", "xor_eq"
    ]

    override func isKeyword(_ word: Substring) -> Bool {
        if word == "pre" || word == "post" {
            return remaining.first(where: { !$0.isWhitespace }) == "("
        }
        return Self.keywords.contains(word)
    }

    override func languageToken(depth: Int) -> Kind? {
        if let prefix = ["R\"", "u8R\"", "uR\"", "UR\"", "LR\""].first(where: { remaining.hasPrefix($0) }) {
            let opener = remaining.dropFirst(prefix.count).prefix(17)
            if let paren = opener.firstIndex(of: "(") {
                let delimiter = opener[..<paren]
                if delimiter.allSatisfy({ !$0.isWhitespace && $0 != ")" && $0 != "\\" && $0.isASCII }) {
                    remaining = remaining[remaining.index(after: paren)...]
                    if let end = remaining.range(of: ")" + delimiter + "\"", options: .literal) {
                        remaining = remaining[end.upperBound...]
                    } else {
                        toEnd()
                    }
                    return .quotedText
                }
            }
        }
        return super.languageToken(depth: depth)
    }
}
