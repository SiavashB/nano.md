import Foundation
import Testing
import UniformTypeIdentifiers
@testable import NanoMD

extension KeywordExample {
    func expectKeyword(in highlights: [MarkdownCodeBlock.Highlight], language: String) {
        let expected = MarkdownCodeBlock.Highlight(kind: .keyword, range: range)
        #expect(highlights.contains(expected), "Expected the entire \(word) in \(language) source: \(source)")
    }
}

extension MarkdownCodeBlock {
    func highlightedKeywords() throws -> [String] {
        try highlights.filter { $0.kind == .keyword }.map { highlight in
            let range = try #require(Range(highlight.range, in: text))
            return String(text[range])
        }
    }
}

struct KeywordHighlightingTests {
    private static let fallback: Set<String> = [
        "as", "break", "case", "catch", "class", "continue", "do", "else", "enum", "finally",
        "for", "if", "import", "in", "package", "private", "public", "return", "super", "throw",
        "try", "var", "while"
    ]

    @Test
    func inventoryHasEveryLanguageAndNoDuplicateKeywords() {
        let languages = KeywordFixture.languages
        #expect(Set(languages.map(\.tag)).count == 15)
        #expect(Set(languages.flatMap(\.fences)).count == 33)
        #expect(Set(languages.flatMap(\.fileExtensions)).count == 29)
        #expect(languages.flatMap(\.keywords).count == 901)
        #expect(languages.flatMap(\.additional).count == 1_794)
        for language in languages {
            let unique = Set(language.keywords.map(\.word))
            #expect(unique.count == language.expectedCount, "Check the \(language.tag) keyword list")
        }
    }

    @Test(arguments: KeywordFixture.languages)
    func highlightsEverySourceFileKeyword(_ language: KeywordFixture) async throws {
        for ext in language.fileExtensions {
            let format = DocumentFormat(fileURL: URL(fileURLWithPath: "/sample.\(ext)"), contentType: .plainText)
            let tag = try #require(format.language)
            #expect(tag == language.tag)
            for example in language.examples {
                let highlights = await CodeBlockHighlighter.fileHighlights(in: example.source, language: tag)
                example.expectKeyword(in: highlights, language: ".\(ext)")
            }
        }
    }

    @Test
    func unlabeledAndUnknownFencesUseOnlyTheSharedVocabulary() throws {
        let names = KeywordFixture.languages.flatMap(\.keywords).map(\.word).filter(Self.isIdentifier)
        let source = Self.fallback.union(names).sorted().joined(separator: " ")
        for tag: String? in [nil, "", "unknown-language"] {
            let block = MarkdownCodeBlock(source, language: tag)
            #expect(try block.highlightedKeywords() == Self.fallback.sorted())
        }
        for tag in ["text", "plaintext"] {
            let block = MarkdownCodeBlock(source + " (\"string\") // comment", language: tag)
            #expect(block.highlights.isEmpty)
        }
    }

    @Test(arguments: KeywordFixture.languages)
    func ignoresKeywordsInCommentsStringsAndLongerNames(_ language: KeywordFixture) throws {
        let tag = language.tag
        let words = language.keywords.map(\.word)
        let text = words.joined(separator: " ")
        let source: String
        let expected: [String]
        switch tag {
        case "html", "xml":
            source = "<!-- \(text) -->\n<n title=\"\(text)\">\(text)</n>"
            expected = ["n", "title", "n"]
        case "css":
            source = "/* \(text) */\np { content: \"\(text)\"; }"
            expected = ["p", "content"]
        default:
            let comment = ["bash", "python", "ruby"].contains(tag) ? "#" : "//"
            let identifiers = words.filter(Self.isIdentifier).map { "name_\($0)_part" }
            source = "\(comment) \(text)\n\"\(text)\"\n" + identifiers.joined(separator: "\n")
            expected = []
        }
        let block = MarkdownCodeBlock(source, language: tag)
        #expect(try block.highlightedKeywords() == expected)
        if tag == "tsx" {
            let element = MarkdownCodeBlock("<span>\(text)</span>", language: tag)
            #expect(try element.highlightedKeywords() == ["span", "span"])
        }
    }

    @Test
    func namedLanguagesDoNotInheritUnrelatedFallbackWords() throws {
        // CSS and markup assign styles by position, including arbitrary user-defined names.
        for language in KeywordFixture.languages where !["css", "html", "xml"].contains(language.tag) {
            let unrelated = Self.fallback.subtracting(language.keywords.map(\.word))
            let block = MarkdownCodeBlock(unrelated.sorted().joined(separator: "\n"), language: language.tag)
            #expect(try block.highlightedKeywords().isEmpty, "Unexpected fallback word in \(language.tag)")
        }
    }

    @Test
    func contextualWordsCanBeOrdinaryNamesOrArguments() throws {
        let examples = [
            ("bash", "echo then fi\nif=1\necho ${if}"),
            ("python", "case = 10\nmatch = 1\ntype(value)\n_ = result"),
            ("javascript", "obj.return"),
            ("ruby", "obj.class"),
            ("csharp", "@if")
        ]
        for (tag, source) in examples {
            let block = MarkdownCodeBlock(source, language: tag)
            #expect(try block.highlightedKeywords().isEmpty, "Unexpected keyword in \(tag): \(source)")
        }
    }

    private static func isIdentifier(_ word: String) -> Bool {
        word.allSatisfy { $0.isLetter || $0.isNumber || $0 == "_" }
    }
}
