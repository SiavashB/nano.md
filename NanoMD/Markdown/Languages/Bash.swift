nonisolated final class BashHighlighter: CodeBlockHighlighter {
    override class var fenceTags: [String] { ["sh", "shell", "bash", "shellscript"] }

    private static let shellSeparators = Set("|&;()<>")
    private static let shellCommand = Interpolation(prefix: "$(", opening: "(", closing: ")")

    // After "for", "select" or "case", one shell word separates the keyword from "in".
    private enum Position { case command, subject, afterSubject, argument }
    private var position = Position.command
    private var shellWordStart = true
    private var shellParameterDepth = 0

    override func advance(depth: Int) -> Kind? {
        guard let first = remaining.first else { return nil }
        let outsideParameter = shellParameterDepth == 0
        let kind = super.advance(depth: depth)
        if first == "\\", source[source.index(before: remaining.startIndex)].isNewline { return kind }
        if outsideParameter {
            if first.isNewline || ";|&()".contains(first) {
                position = .command
            } else if shellWordStart, !first.isWhitespace, kind != .comment, kind != .keyword,
                      !isCommandPrefix(first) {
                position = position == .subject ? .afterSubject : .argument
            }
        }
        shellWordStart = Self.isShellWordBoundary(first)
        return kind
    }

    private func isCommandPrefix(_ first: Character) -> Bool {
        position == .command && (first == "!" || first == "{")
            && (remaining.first.map(Self.isShellWordBoundary) ?? true)
    }

    override func languageToken(depth: Int) -> Kind? {
        if shellWordStart && shellParameterDepth == 0 && take("#") { return lineComment() }
        if take("$'") { return quoted(until: "'", multiline: true) }
        if take("$\"") || take("\"") {
            return quoted(until: "\"", multiline: true,
                          interpolations: [Self.dollarBraces, Self.shellCommand], depth: depth)
        }
        if take("'") { return quoted(until: "'", multiline: true, escape: nil) }
        if take("`") { return quoted(until: "`", multiline: true) }
        if take("\\") {
            remaining = remaining.dropFirst()
            return nil
        }
        if remaining.first == "$" {
            remaining.removeFirst()
            if remaining.first == "{" {
                shellParameterDepth += 1
            } else {
                remaining = remaining.drop(while: Self.isShellNameCharacter)
            }
            return nil
        } else if shellParameterDepth > 0 && remaining.first == "}" {
            shellParameterDepth -= 1
        }
        let word = remaining.prefix(while: Self.isShellNameCharacter)
        if !word.isEmpty {
            remaining = remaining[word.endIndex...]
            guard shellWordStart, shellParameterDepth == 0,
                  remaining.first.map(Self.isShellWordBoundary) ?? true else { return nil }
            guard position == .command || (position == .afterSubject && word == "in") else { return nil }
            switch word {
            case "for", "select", "case":
                position = .subject
            case "if", "then", "elif", "else", "while", "until", "do", "time", "coproc":
                position = .command
            case "fi", "done", "esac", "function", "in":
                position = .argument
            default: return nil
            }
            return .keyword
        }
        return nil
    }

    private static func isShellNameCharacter(_ character: Character) -> Bool {
        character != "$" && isIdentifierCharacter(character)
    }

    private static func isShellWordBoundary(_ character: Character) -> Bool {
        character.isWhitespace || shellSeparators.contains(character)
    }

    override func skipInterpolation(_ interpolation: Interpolation, depth: Int) {
        let outerWordStart = shellWordStart
        let outerParameterDepth = shellParameterDepth
        let outerPosition = position
        position = .command
        shellWordStart = true
        if interpolation.opening == "{" { shellParameterDepth += 1 }
        super.skipInterpolation(interpolation, depth: depth)
        shellWordStart = outerWordStart
        shellParameterDepth = outerParameterDepth
        position = outerPosition
    }
}
