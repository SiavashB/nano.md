import Foundation
import Testing
@testable import NanoMD

// Keep the test vocabulary independent of the scanner tables. Each example marks one
// complete keyword, even when the surrounding syntax also contains highlighted words.
struct KeywordExample: Sendable {
    let prefix: String
    let word: String
    let suffix: String
    let expectedKind: MarkdownCodeBlock.Highlight.Kind

    init(_ prefix: String, _ word: String, _ suffix: String, kind: MarkdownCodeBlock.Highlight.Kind = .keyword) {
        self.prefix = prefix
        self.word = word
        self.suffix = suffix
        self.expectedKind = kind
    }

    var source: String { prefix + word + suffix + "\n" }
    var range: NSRange { NSRange(location: prefix.utf16.count, length: word.utf16.count) }
}

struct KeywordFixture: Sendable, CustomTestStringConvertible {
    let tag: String
    let aliases: [String]
    let fileExtensions: [String]
    let expectedCount: Int
    let keywords: [KeywordExample]
    let additional: [KeywordExample]

    var testDescription: String { tag }
    var fences: [String] { [tag] + aliases }
    var examples: [KeywordExample] { keywords + additional }

    // The December 2026 language reference inventory counts each spelling once per mode.
    // Directives, markup names and CSS value names are checked separately from those counts.
    static let languages: [KeywordFixture] = [
        KeywordFixture(tag: "bash", aliases: ["sh", "shell", "shellscript"], fileExtensions: ["sh", "bash"],
                       expectedCount: 17, keywords: bash, additional: []),
        KeywordFixture(tag: "python", aliases: ["py", "python3"], fileExtensions: ["py"],
                       expectedCount: 40, keywords: python, additional: []),
        KeywordFixture(tag: "swift", aliases: [], fileExtensions: ["swift"],
                       expectedCount: 118, keywords: swift, additional: swiftAdditional),
        KeywordFixture(tag: "javascript", aliases: ["js"], fileExtensions: ["js", "mjs", "cjs"],
                       expectedCount: 55, keywords: javascript, additional: []),
        KeywordFixture(tag: "typescript", aliases: ["ts", "mts", "cts"], fileExtensions: ["ts", "mts", "cts"],
                       expectedCount: 84, keywords: typescript, additional: typescriptAdditional),
        KeywordFixture(tag: "tsx", aliases: [], fileExtensions: ["tsx"],
                       expectedCount: 84, keywords: typescript, additional: tsxAdditional),
        KeywordFixture(tag: "java", aliases: [], fileExtensions: ["java"],
                       expectedCount: 68, keywords: java, additional: javaAdditional),
        KeywordFixture(tag: "kotlin", aliases: ["kt", "kts"], fileExtensions: ["kt", "kts"],
                       expectedCount: 79, keywords: kotlin, additional: kotlinAdditional),
        KeywordFixture(tag: "c", aliases: [], fileExtensions: ["c", "h"],
                       expectedCount: 59, keywords: c, additional: cAdditional),
        KeywordFixture(tag: "cpp", aliases: ["c++", "cxx"], fileExtensions: ["cc", "cpp", "cxx", "hh", "hpp", "hxx"],
                       expectedCount: 96, keywords: cpp, additional: cppAdditional),
        KeywordFixture(tag: "csharp", aliases: ["c#", "cs"], fileExtensions: ["cs"],
                       expectedCount: 126, keywords: csharp, additional: csharpAdditional),
        KeywordFixture(tag: "ruby", aliases: ["rb"], fileExtensions: ["rb"],
                       expectedCount: 41, keywords: ruby, additional: []),
        KeywordFixture(tag: "css", aliases: [], fileExtensions: ["css"],
                       expectedCount: 6, keywords: css, additional: cssAdditional),
        KeywordFixture(tag: "html", aliases: ["htm"], fileExtensions: ["html", "htm"],
                       expectedCount: 1, keywords: html, additional: htmlAdditional),
        KeywordFixture(tag: "xml", aliases: ["xhtml"], fileExtensions: ["xml", "xhtml"],
                       expectedCount: 27, keywords: xml, additional: xmlAdditional)
    ]

    private static func words(
        _ list: String, before: String = "", after: String = "", kind: MarkdownCodeBlock.Highlight.Kind = .keyword
    ) -> [KeywordExample] {
        list.split(whereSeparator: \.isWhitespace).map { KeywordExample(before, String($0), after, kind: kind) }
    }

    // Bash reserved words in command, loop and case positions.
    private static let bash: [KeywordExample] = [
        KeywordExample("", "case", " \"$x\" in a) echo a ;; esac"),
        KeywordExample("", "coproc", " worker { echo hello; }"),
        KeywordExample("while read name; ", "do", " echo \"$name\"; done"),
        KeywordExample("while read name; do echo \"$name\"; ", "done", ""),
        KeywordExample("if a; then b; ", "elif", " c; then d; fi"),
        KeywordExample("if a; then b; ", "else", " c; fi"),
        KeywordExample("case \"$x\" in a) echo a ;; ", "esac", ""),
        KeywordExample("if npm run check; then\n  echo \"Ready for review\"\n", "fi", ""),
        KeywordExample("", "for", " f in a b; do echo \"$f\"; done"),
        KeywordExample("", "function", " run() { echo done; }"),
        KeywordExample("", "if", " npm run check; then\n  echo \"Ready for review\"\nfi"),
        KeywordExample("for f ", "in", " a b; do echo \"$f\"; done"),
        KeywordExample("", "select", " choice in a b; do break; done"),
        KeywordExample("if npm run check; ", "then", "\n  echo \"Ready for review\"\nfi"),
        KeywordExample("", "time", " echo hello"),
        KeywordExample("", "until", " ready; do sleep 1; done"),
        KeywordExample("", "while", " read name; do echo \"$name\"; done")
    ]

    // Python 3.15 reserved and soft keywords.
    private static let python: [KeywordExample] = words("""
        and as assert async await break class continue del elif else except False finally for from global
        if import in is lambda None nonlocal not or pass raise return True try while with yield
        """) + [
        KeywordExample("", "def", " ready():\n    return True"),
        KeywordExample("match value:\n    case ", "_", ": pass"),
        KeywordExample("match value:\n    ", "case", " 0: pass"),
        KeywordExample("", "lazy", " import json"),
        KeywordExample("", "match", " value:\n    case 0: pass"),
        KeywordExample("", "type", " Name = str")
    ]

    // Swift 6.4, including contextual and number sign keywords.
    private static let swift: [KeywordExample] = words("""
        _ Any as associatedtype await borrowing break case catch class consuming continue default defer
        deinit do else enum extension fallthrough false fileprivate for guard if import in init inout
        internal is nil nonisolated open operator precedencegroup private protocol public repeat rethrows
        return Self self static struct subscript super switch throw throws true try typealias var where
        while assignment associativity async borrow consume convenience copy didSet discard distributed
        dynamic each final get higherThan indirect infix isolated lazy left lowerThan macro mutate mutating
        none nonmutating nonsending optional override package postfix precedence prefix Protocol required
        right safe sending set Type unowned unsafe weak willSet #available #colorLiteral #fileLiteral
        #imageLiteral #keyPath #selector #sourceLocation #unavailable
        """) + [
        KeywordExample("", "func", " status(ready: Bool) -> String { if ready { return \"ok\" }; return \"no\" }"),
        KeywordExample("", "let", " x = \"<tag>\""),
        KeywordExample("", "actor", " Cart {}"),
        KeywordExample("var value: ", "any", " Equatable"),
        KeywordExample("func f() -> ", "some", " View {}"),
        KeywordExample("#if DEBUG\n", "#else", "\n#endif"),
        KeywordExample("#if DEBUG\n", "#elseif", " TEST\n#endif"),
        KeywordExample("#if DEBUG\n", "#endif", ""),
        KeywordExample("", "#if", " DEBUG\n#endif")
    ]

    private static let swiftAdditional: [KeywordExample] = words("""
        yield yielding #column #dsohandle #error #externalMacro #file #fileID #filePath #function #line
        #warning
        """)

    // ECMAScript 2027 draft, including strict-mode and contextual forms.
    private static let javascript: [KeywordExample] = words("""
        break case catch class continue debugger default delete do else export extends false finally for if
        import in instanceof new null return super switch this throw true try typeof var void while with
        enum await let static yield implements interface package private protected public
        """) + [
        KeywordExample("", "const", " id = 1;"),
        KeywordExample("", "function", " test() {}"),
        KeywordExample("import {x ", "as", " y} from \"example\""),
        KeywordExample("", "async", " function run() {}"),
        KeywordExample("import {x} ", "from", " \"example\""),
        KeywordExample("class X { ", "get", " size() { return 1 } }"),
        KeywordExample("import.", "meta", ".url"),
        KeywordExample("for (const item ", "of", " list) {}"),
        KeywordExample("class X { ", "set", " size(x) {} }"),
        KeywordExample("new.", "target", ""),
        KeywordExample("", "using", " resource = open();")
    ]

    // TypeScript 6 scanner vocabulary. TSX uses the same words in code.
    private static let typescript: [KeywordExample] = words("""
        break case catch class const continue debugger default delete do else export extends false finally
        for if import in instanceof new null return super switch this throw true try typeof var void while
        with enum await let static yield implements interface package private protected public abstract
        accessor any assert asserts bigint boolean declare global infer intrinsic is keyof module namespace
        never number object out override readonly string symbol type undefined unique unknown
        """) + [
        KeywordExample("", "function", " test() {}"),
        KeywordExample("import {x ", "as", " y} from \"example\""),
        KeywordExample("", "async", " function run() {}"),
        KeywordExample("import {x} ", "from", " \"example\""),
        KeywordExample("class X { ", "get", " size() { return 1 } }"),
        KeywordExample("for (const item ", "of", " list) {}"),
        KeywordExample("class X { ", "set", " size(x) {} }"),
        KeywordExample("", "using", " resource = open();"),
        KeywordExample("class X { ", "constructor", "() {} }"),
        KeywordExample("import ", "defer", " * as x from \"./x.js\";"),
        KeywordExample("import x = ", "require", "(\"pkg\");"),
        KeywordExample("const id = 1 ", "satisfies", " number;")
    ]

    private static let typescriptAdditional: [KeywordExample] = words("immediate") + [
        KeywordExample("import.", "meta", ".url"),
        KeywordExample("new.", "target", "")
    ]

    private static let tsxAdditional: [KeywordExample] = typescriptAdditional + [
        KeywordExample("const el = <", "App.Header", " />"),
        KeywordExample("const el = <", "Card", " />"),
        KeywordExample("const el = <Card ", "aria-label", "=\"example\" />"),
        KeywordExample("const el = <Card ", "data-topic", "=\"example\" />")
    ]

    // Java SE 27 reserved and contextual keywords.
    private static let java: [KeywordExample] = words("""
        abstract assert boolean break byte case catch char class const continue default do double else enum
        extends final finally float for goto if implements import instanceof int interface long native new
        package private protected public return short static strictfp super switch synchronized this throw
        throws transient try void volatile while exports module open opens permits provides requires sealed
        to transitive uses with yield
        """) + [
        KeywordExample("for (var ", "_", " : values) {}"),
        KeywordExample("", "non-sealed", " class C extends B {}"),
        KeywordExample("", "record", " Point(int x, int y) {}"),
        KeywordExample("", "var", " count = 0;"),
        KeywordExample("case String s ", "when", " s.isBlank() -> 0;")
    ]

    private static let javaAdditional: [KeywordExample] = words("false null true")

    // Kotlin hard, soft and modifier keywords.
    private static let kotlin: [KeywordExample] = words("""
        as break class continue do else false for if in interface is null object package return super this
        throw true try typealias typeof val var when while by catch constructor context delegate dynamic
        field file finally get import init param property receiver set setparam value where abstract actual
        annotation companion const crossinline data enum expect external final infix inline inner internal
        lateinit noinline open operator out override private protected public reified sealed suspend
        tailrec vararg
        """) + [
        KeywordExample("if (x ", "!in", " items) return"),
        KeywordExample("if (x ", "!is", " Int) return"),
        KeywordExample("val x = target ", "as?", " String"),
        KeywordExample("", "fun", " echo(value: Int) = value")
    ]

    private static let kotlinAdditional: [KeywordExample] = [
        KeywordExample("@", "all", ":Example val a = 1")
    ]

    // C23, including the five alternate spellings.
    private static let c: [KeywordExample] = words("""
        _Atomic _BitInt _Complex _Decimal128 _Decimal32 _Decimal64 _Generic _Imaginary _Noreturn alignas
        alignof auto bool break case char const constexpr continue default do double else enum extern false
        float for goto if inline int long nullptr register restrict return short signed sizeof static
        static_assert struct switch thread_local true typedef typeof typeof_unqual union unsigned void
        volatile while _Alignas _Alignof _Bool _Static_assert _Thread_local
        """)

    private static let cAdditional: [KeywordExample] = words("""
        #define #elif #elifdef #elifndef #else #embed #endif #error #if #ifdef #ifndef #include #line
        #pragma #undef #warning
        """)

    // C++23, including alternative operators and contextual identifiers.
    private static let cpp: [KeywordExample] = words("""
        alignas alignof asm auto bool break case catch char char16_t char32_t char8_t class co_await
        co_return co_yield concept const const_cast consteval constexpr constinit continue decltype default
        delete do double dynamic_cast else enum explicit export extern false float for friend goto if
        inline int long mutable namespace new noexcept nullptr operator private protected public register
        reinterpret_cast requires return short signed sizeof static static_assert static_cast struct switch
        template this thread_local throw true try typedef typeid typename union unsigned using virtual void
        volatile wchar_t while and and_eq bitand bitor compl not not_eq or or_eq xor xor_eq
        """) + [
        KeywordExample("struct X ", "final", " {};"),
        KeywordExample("", "import", " <iostream>;"),
        KeywordExample("export ", "module", " Example;"),
        KeywordExample("void f() ", "override", ";")
    ]

    private static let cppAdditional: [KeywordExample] = words("""
        contract_assert #define #elif #elifdef #elifndef #else #endif #error #if #ifdef #ifndef #include
        #line #pragma #undef #warning
        """) + [
        KeywordExample("int f(int x) ", "post", "(x > 0);"),
        KeywordExample("int f(int x) ", "pre", "(x > 0);")
    ]

    // C# 15 reserved and contextual keywords.
    private static let csharp: [KeywordExample] = words("""
        abstract as base bool break byte case catch char checked class const continue decimal default
        delegate do double else enum event explicit extern false finally fixed float for foreach goto if
        implicit in int interface internal is lock long namespace new null object operator out override
        params private protected public readonly ref return sbyte sealed short sizeof stackalloc static
        string struct switch this throw true try typeof uint ulong unchecked unsafe ushort using virtual
        void volatile while add alias allows and args ascending await by closed descending dynamic equals
        extension field file from get global group init into join let managed nameof nint not notnull nuint
        on or orderby partial remove required safe scoped select set union unmanaged value when with yield
        """) + [
        KeywordExample("", "async", " Task Run() {}"),
        KeywordExample("public ", "record", " Note(string Name);"),
        KeywordExample("", "var", " value = 1;"),
        KeywordExample("class A<T> ", "where", " T : class {}")
    ]

    private static let csharpAdditional: [KeywordExample] = words("""
        #define #elif #else #endif #endregion #error #if #line #nullable #pragma #region #undef #warning
        #:include #:package #:project #:property #:ref #:sdk
        """)

    // Ruby 4.0, including special constants.
    private static let ruby: [KeywordExample] = words("""
        __ENCODING__ __FILE__ __LINE__ alias and BEGIN begin break case class def do else elsif END end
        ensure false for if in module next nil not or redo rescue retry return self super true undef unless
        until when while yield
        """) + [
        KeywordExample("", "defined?", "(example)"),
        KeywordExample("if ready ", "then", " 1 end")
    ]

    // CSS Cascade 5 global values and the priority annotation.
    private static let css: [KeywordExample] =
        words("inherit initial revert revert-layer unset", before: "p { color: ", after: "; }", kind: .cssValue) + [
            KeywordExample("p { color: red ", "!important", "; }", kind: .cssKeyword)
        ]

    // Named properties and literal values from the MDN CSS property grammars.
    private static let cssProperties: [KeywordExample] = words("""
        -webkit-line-clamp -webkit-text-fill-color -webkit-text-stroke -webkit-text-stroke-color
        -webkit-text-stroke-width accent-color align-content align-items align-self alignment-baseline all
        animation animation-composition animation-delay animation-direction animation-duration
        animation-fill-mode animation-iteration-count animation-name animation-play-state
        animation-timing-function animation-trigger appearance aspect-ratio backdrop-filter
        backface-visibility background background-attachment background-blend-mode background-clip
        background-color background-image background-origin background-position background-position-x
        background-position-y background-repeat background-size baseline-shift baseline-source block-size
        border border-block border-block-color border-block-end border-block-end-color
        border-block-end-style border-block-end-width border-block-start border-block-start-color
        border-block-start-style border-block-start-width border-block-style border-block-width
        border-bottom border-bottom-color border-bottom-left-radius border-bottom-right-radius
        border-bottom-style border-bottom-width border-collapse border-color border-end-end-radius
        border-end-start-radius border-image border-image-outset border-image-repeat border-image-slice
        border-image-source border-image-width border-inline border-inline-color border-inline-end
        border-inline-end-color border-inline-end-style border-inline-end-width border-inline-start
        border-inline-start-color border-inline-start-style border-inline-start-width border-inline-style
        border-inline-width border-left border-left-color border-left-style border-left-width border-radius
        border-right border-right-color border-right-style border-right-width border-shape border-spacing
        border-start-end-radius border-start-start-radius border-style border-top border-top-color
        border-top-left-radius border-top-right-radius border-top-style border-top-width border-width
        bottom box-decoration-break box-shadow box-sizing break-after break-before break-inside
        caption-side caret caret-animation caret-color caret-shape clear clip-path clip-rule color
        color-interpolation color-interpolation-filters color-scheme column-count column-fill column-gap
        column-height column-rule column-rule-color column-rule-style column-rule-width column-span
        column-width column-wrap columns contain contain-intrinsic-block-size contain-intrinsic-height
        contain-intrinsic-inline-size contain-intrinsic-size contain-intrinsic-width container
        container-name container-type content content-visibility corner-block-end-shape
        corner-block-start-shape corner-bottom-left-shape corner-bottom-right-shape corner-bottom-shape
        corner-end-end-shape corner-end-start-shape corner-inline-end-shape corner-inline-start-shape
        corner-left-shape corner-right-shape corner-shape corner-start-end-shape corner-start-start-shape
        corner-top-left-shape corner-top-right-shape corner-top-shape counter-increment counter-reset
        counter-set cursor cx cy d direction display dominant-baseline dynamic-range-limit empty-cells fill
        fill-opacity fill-rule filter flex flex-basis flex-direction flex-flow flex-grow flex-line-count
        flex-shrink flex-wrap float flood-color flood-opacity font font-family font-feature-settings
        font-kerning font-language-override font-optical-sizing font-palette font-size font-size-adjust
        font-style font-synthesis font-synthesis-small-caps font-synthesis-style font-synthesis-weight
        font-variant font-variant-alternates font-variant-caps font-variant-east-asian font-variant-emoji
        font-variant-ligatures font-variant-numeric font-variant-position font-variation-settings
        font-weight forced-color-adjust frame-sizing gap grid grid-area grid-auto-columns grid-auto-flow
        grid-auto-rows grid-column grid-column-end grid-column-start grid-row grid-row-end grid-row-start
        grid-template grid-template-areas grid-template-columns grid-template-rows hanging-punctuation
        height hyphenate-character hyphenate-limit-chars hyphens image-orientation image-rendering
        initial-letter inline-size inset inset-block inset-block-end inset-block-start inset-inline
        inset-inline-end inset-inline-start interactivity interest-delay interest-delay-end
        interest-delay-start isolation justify-content justify-items justify-self left letter-spacing
        lighting-color line-break line-clamp line-height list-style list-style-image list-style-position
        list-style-type margin margin-block margin-block-end margin-block-start margin-bottom margin-inline
        margin-inline-end margin-inline-start margin-left margin-right margin-top marker marker-end
        marker-mid marker-start mask mask-border mask-border-mode mask-border-outset mask-border-repeat
        mask-border-slice mask-border-source mask-border-width mask-clip mask-composite mask-image
        mask-mode mask-origin mask-position mask-repeat mask-size mask-type math-depth math-style
        max-block-size max-height max-inline-size max-width min-block-size min-height min-inline-size
        min-width mix-blend-mode object-fit object-position offset offset-anchor offset-distance
        offset-path offset-position offset-rotate opacity order orphans outline outline-color
        outline-offset outline-style outline-width overflow overflow-anchor overflow-block
        overflow-clip-margin overflow-inline overflow-wrap overflow-x overflow-y overscroll-behavior
        overscroll-behavior-block overscroll-behavior-inline overscroll-behavior-x overscroll-behavior-y
        padding padding-block padding-block-end padding-block-start padding-bottom padding-inline
        padding-inline-end padding-inline-start padding-left padding-right padding-top page paint-order
        path-length perspective perspective-origin place-content place-items place-self pointer-events
        position print-color-adjust quotes r reading-flow reading-order resize right rotate row-gap
        ruby-align ruby-overhang ruby-position rx ry scale scroll-axis-lock scroll-behavior scroll-margin
        scroll-margin-block scroll-margin-block-end scroll-margin-block-start scroll-margin-bottom
        scroll-margin-inline scroll-margin-inline-end scroll-margin-inline-start scroll-margin-left
        scroll-margin-right scroll-margin-top scroll-marker-group scroll-padding scroll-padding-block
        scroll-padding-block-end scroll-padding-block-start scroll-padding-bottom scroll-padding-inline
        scroll-padding-inline-end scroll-padding-inline-start scroll-padding-left scroll-padding-right
        scroll-padding-top scroll-snap-align scroll-snap-stop scroll-snap-type scroll-target-group
        scrollbar-color scrollbar-gutter scrollbar-width shape-image-threshold shape-margin shape-outside
        shape-rendering stop-color stop-opacity stroke stroke-dasharray stroke-dashoffset stroke-linecap
        stroke-linejoin stroke-miterlimit stroke-opacity stroke-width tab-size table-layout text-align
        text-align-last text-anchor text-autospace text-autospace-size text-box text-box-edge text-box-trim
        text-combine-upright text-decoration text-decoration-color text-decoration-inset
        text-decoration-line text-decoration-skip-ink text-decoration-skip-spaces text-decoration-style
        text-decoration-thickness text-emphasis text-emphasis-color text-emphasis-position
        text-emphasis-style text-fit text-indent text-justify text-orientation text-overflow text-rendering
        text-shadow text-transform text-underline-offset text-underline-position text-wrap text-wrap-mode
        text-wrap-style timeline-trigger timeline-trigger-activation-range
        timeline-trigger-activation-range-end timeline-trigger-activation-range-start
        timeline-trigger-active-range timeline-trigger-active-range-end timeline-trigger-active-range-start
        timeline-trigger-name timeline-trigger-source top touch-action transform transform-box
        transform-origin transform-style transition transition-behavior transition-delay
        transition-duration transition-property transition-timing-function translate trigger-scope
        unicode-bidi user-select vector-effect vertical-align view-transition-class view-transition-group
        view-transition-name view-transition-scope visibility white-space white-space-collapse widows width
        will-change window-drag word-break word-spacing word-wrap writing-mode x y z-index zoom
        """, before: "p { ", after: ": initial; }", kind: .cssProperty)

    private static let cssValues: [KeywordExample] = words("""
        -infinity a98-rgb absolute AccentColor AccentColorText accumulate ActiveBorder ActiveCaption
        ActiveText add after alias aliceblue all all-petite-caps all-scroll all-small-caps allow-discrete
        allow-end alpha alphabetic alternate alternate-reverse always anchor-center antiquewhite any
        anywhere AppWorkspace aqua aquamarine arcs at auto auto-add auto-fill auto-fit auto-flow
        auto-phrase avoid avoid-column avoid-page avoid-region azure Background backwards balance bar
        baseline before beige bevel bidi-override bisque black blanchedalmond blink block blue blueviolet
        bold bolder border-area border-box both both-edges bottom break-all break-spaces break-word brown
        burlywood butt button ButtonBorder ButtonFace ButtonHighlight ButtonShadow ButtonText cadetblue
        Canvas CanvasText cap cap-height capitalize caption CaptionText cell center central ch-width
        chartreuse checkbox chocolate circle clip clone close-quote closest-corner closest-side col-resize
        collapse color color-burn color-dodge column column-reverse common-ligatures compact condensed
        consistent constrained contain content content-block-size content-box content-height
        content-inline-size content-width contents context-fill context-menu context-stroke contextual copy
        coral cornflowerblue cornsilk cover crimson crisp-edges crispEdges crosshair currentColor cursive
        cyan dark darkblue darkcyan darken darkgoldenrod darkgray darkgreen darkgrey darkkhaki darkmagenta
        darkolivegreen darkorange darkorchid darkred darksalmon darkseagreen darkslateblue darkslategray
        darkslategrey darkturquoise darkviolet dashed decreasing deeppink deepskyblue default dense
        diagonal-fractions difference digits dimgray dimgrey discretionary-ligatures display-p3
        display-p3-linear dodgerblue dot dotted double double-circle e e-resize each-line ease ease-in
        ease-in-out ease-out economy ellipse ellipsis embed emoji end entry entry-crossing evenodd
        ew-resize ex ex-height exact exclude exclusion exit exit-crossing expanded extra-condensed
        extra-expanded fangsong fantasy farthest-corner farthest-side Field FieldText fill fill-box filled
        firebrick first fit-content fixed fixed-position flat flex flex-end flex-flow flex-start
        flex-visual flip floralwhite flow flow-root force-end forestgreen forwards from from-font
        from-image fuchsia full-size-kana full-width gainsboro geometricPrecision ghostwhite gold goldenrod
        grab grabbing grammar-error gray GrayText green greenyellow grey grid grid-columns grid-order
        grid-rows groove grow hanging hard-light height help hidden hide Highlight HighlightText
        historical-forms historical-ligatures honeydew horizontal horizontal-tb hotpink hsl hue hwb
        ic-height ic-width icon ideographic ideographic-ink in InactiveBorder InactiveCaption
        InactiveCaptionText increasing indianred indigo inert infinite infinity InfoBackground InfoText
        inline inline-block inline-end inline-flex inline-grid inline-list-item inline-size inline-start
        inline-table inset inside inter-character inter-word intersect isolate isolate-override italic
        ivory jis04 jis78 jis83 jis90 jump-both jump-end jump-none jump-start justify keep-all khaki lab
        large larger last lavender lavenderblush lawngreen layout lch left legacy lemonchiffon light
        lightblue lightcoral lightcyan lighten lighter lightgoldenrodyellow lightgray lightgreen lightgrey
        lightpink lightsalmon lightseagreen lightskyblue lightslategray lightslategrey lightsteelblue
        lightyellow lime limegreen line-through linear linearRGB linen lining-nums LinkText list-item
        listbox local longer loose lowercase ltr luminance luminosity magenta mandatory manipulation manual
        margin-box Mark markers MarkText maroon match-element match-parent match-source math math-auto
        mathematical max-content medium mediumaquamarine mediumblue mediumorchid mediumpurple
        mediumseagreen mediumslateblue mediumspringgreen mediumturquoise mediumvioletred Menu menulist
        menulist-button MenuText message-box meter middle midnightblue min-content mintcream mistyrose
        miter miter-clip mixed moccasin monospace move multiply n-resize NaN navajowhite navy ne-resize
        nearest nesw-resize no-clip no-close-quote no-common-ligatures no-contextual
        no-discretionary-ligatures no-drop no-historical-ligatures no-limit no-open-quote no-repeat
        non-rotation non-scaling-size non-scaling-stroke none nonzero normal not-allowed notch nowrap
        ns-resize number nw-resize nwse-resize oblique off oklab oklch oldlace oldstyle-nums olive
        olivedrab on only open open-quote optimizeLegibility optimizeSpeed orange orangered orchid ordinal
        outset outside over overlay overline padding-box page paint painted palegoldenrod palegreen
        paleturquoise palevioletred pan-down pan-left pan-right pan-up pan-x pan-y papayawhip pause paused
        peachpuff per-line per-line-all peru petite-caps pi pinch-zoom pink pixelated plaintext play
        play-backwards play-forwards play-once plum plus-darker plus-lighter pointer position powderblue
        pre pre-line pre-wrap preserve preserve-3d preserve-breaks preserve-parent-color preserve-spaces
        pretty progress progress-bar prophoto-rgb proportional-nums proportional-width proximity purple
        radio raw-string rebeccapurple rec2020 recto red region relative repeat repeat-x repeat-y replace
        replay reset reverse ridge right root rosybrown round row row-resize row-reverse royalblue rtl ruby
        ruby-base ruby-base-container ruby-text ruby-text-container run-in running s-resize saddlebrown
        safe salmon sandybrown sans-serif saturation scale-down scoop screen scroll scroll-position
        scroll-state Scrollbar se-resize seagreen searchfield seashell SelectedItem SelectedItemText self
        self-block self-end self-inline self-start semi-condensed semi-expanded separate serif sesame
        shorter show shrink sides sideways sideways-lr sideways-rl sienna silver simplified size skyblue
        slashed-zero slateblue slategray slategrey slice small small-caps small-caption smaller smooth snow
        soft-light solid source-order space space-around space-between space-evenly span spelling-error
        springgreen square squircle srgb srgb-linear stable stacked-fractions standard start static
        status-bar steelblue step-end step-start sticky stretch strict stroke stroke-box style sub subgrid
        subtract super sw-resize system-ui table table-caption table-cell table-column table-column-group
        table-footer-group table-header-group table-row table-row-group tabular-nums tan teal text
        text-after-edge text-before-edge text-bottom text-top textarea textfield thick thin thistle
        ThreeDDarkShadow ThreeDFace ThreeDHighlight ThreeDLightShadow ThreeDShadow titling-caps to tomato
        top traditional transparent triangle trim-both trim-end trim-start turquoise ui-monospace
        ui-rounded ui-sans-serif ui-serif ultra-condensed ultra-expanded under underline underscore unicase
        unicode unsafe uppercase upright verso vertical vertical-lr vertical-rl vertical-text view-box
        violet visible visibleFill visiblePainted visibleStroke VisitedText w-resize wait wavy weight wheat
        white whitesmoke width Window WindowFrame WindowText wrap wrap-reverse x x-end x-large x-small
        x-start xx-large xx-small xxx-large xyz xyz-d50 xyz-d65 y y-end y-start yellow yellowgreen z
        zoom-in zoom-out
        """, before: "p { --sample: ", after: "; }", kind: .cssValue)

    private static let cssAdditional: [KeywordExample] = cssProperties + cssValues +
        words("""
        @charset @container @counter-style @font-face @font-feature-values @font-palette-values @import
        @keyframes @layer @media @namespace @page @property @scope @starting-style @supports
        @view-transition @document @position-try @bottom-center @bottom-left @bottom-left-corner
        @bottom-right @bottom-right-corner @left-bottom @left-middle @left-top @right-bottom @right-middle
        @right-top @top-center @top-left @top-left-corner @top-right @top-right-corner @annotation
        @character-variant @ornaments @styleset @stylistic @swash @color-profile @custom-media @else
        @function @when
        """, after: " x {}", kind: .cssKeyword) +
        words("calc var min max clamp rgb linear-gradient", before: "p { width: ", after: "(1); }", kind: .cssValue) + [
        KeywordExample(".", "card", " {}", kind: .cssSelector),
        KeywordExample("#", "main", " {}", kind: .cssSelector),
        KeywordExample("", "h2", " {}", kind: .cssSelector),
        KeywordExample("p { color: ", "revert-rule", "; }", kind: .cssValue),
        KeywordExample("p { ", "--accent", ": initial; }", kind: .cssProperty),
        KeywordExample("p:", "hover", " {}", kind: .cssSelector)
    ]

    // HTML doctype, element and attribute names, and embedded code.
    private static let html: [KeywordExample] = [
        KeywordExample("<!", "DOCTYPE", " html>")
    ]

    // Element and attribute names from the HTML Living Standard indices.
    private static let htmlElements: [KeywordExample] = words("""
        a abbr address area article aside audio b base bdi bdo blockquote body br button canvas caption
        cite code col colgroup data datalist dd del details dfn dialog div dl dt em embed fieldset
        figcaption figure footer form h1 h2 h3 h4 h5 h6 head header hgroup hr html i iframe img input ins
        kbd label legend li link main map mark math menu meta meter nav noscript object ol optgroup option
        output p picture pre progress q rp rt ruby s samp script search section select selectedcontent slot
        small source span strong style sub summary sup svg table tbody td template textarea tfoot th thead
        time title tr track u ul var video wbr
        """, before: "<", after: ">")

    private static let htmlAttributes: [KeywordExample] = words("""
        abbr accept accept-charset accesskey action allow allowfullscreen alpha alt as async autocapitalize
        autocomplete autocorrect autofocus autoplay blocking charset checked cite class closedby color
        colorspace cols colspan command commandfor content contenteditable controls coords crossorigin
        customelementregistry data datetime decoding default defer dir dirname disabled download draggable
        enctype enterkeyhint fetchpriority for form formaction formenctype formmethod formnovalidate
        formtarget headers headingoffset headingreset height hidden high href hreflang http-equiv id
        imagesizes imagesrcset inert inputmode integrity is ismap itemid itemprop itemref itemscope
        itemtype kind label lang list loading loop low max maxlength media method min minlength multiple
        muted name nomodule nonce novalidate open optimum pattern ping placeholder playsinline popover
        popovertarget popovertargetaction poster preload readonly referrerpolicy rel required reversed rows
        rowspan sandbox scope selected shadowrootclonable shadowrootcustomelementregistry
        shadowrootdelegatesfocus shadowrootmode shadowrootserializable shadowrootslotassignment shape size
        sizes slot span spellcheck src srcdoc srclang srcset start step style switch tabindex target title
        translate type usemap value width wrap writingsuggestions
        """, before: "<div ", after: "=\"example\">")

    private static let htmlEvents: [KeywordExample] = words("""
        onafterprint onauxclick onbeforeinput onbeforematch onbeforeprint onbeforetoggle onbeforeunload
        onblur oncancel oncanplay oncanplaythrough onchange onclick onclose oncommand oncontextlost
        oncontextmenu oncontextrestored oncopy oncuechange oncut ondblclick ondrag ondragend ondragenter
        ondragleave ondragover ondragstart ondrop ondurationchange onemptied onended onerror onfocus
        onformdata onhashchange oninput oninvalid onkeydown onkeypress onkeyup onlanguagechange onload
        onloadeddata onloadedmetadata onloadstart onmessage onmessageerror onmousedown onmouseenter
        onmouseleave onmousemove onmouseout onmouseover onmouseup onoffline ononline onpagehide
        onpagereveal onpageshow onpageswap onpaste onpause onplay onplaying onpopstate onprogress
        onratechange onrejectionhandled onreset onresize onscroll onscrollend onsecuritypolicyviolation
        onseeked onseeking onselect onslotchange onstalled onstorage onsubmit onsuspend ontimeupdate
        ontoggle onunhandledrejection onunload onvolumechange onwaiting onwheel
        """, before: "<div ", after: "=\"example\">")

    private static let embeddedScripts: [KeywordExample] = javascript.map {
        KeywordExample("<script type=\"module\">" + $0.prefix, $0.word, $0.suffix + "</script>")
    }

    private static let htmlAdditional: [KeywordExample] =
        htmlElements + htmlAttributes + htmlEvents + embeddedScripts + [
            KeywordExample("<div ", "aria-label", "=\"example\">"),
            KeywordExample("<div ", "data-topic", "=\"example\">"),
            KeywordExample("<", "nano-note", "></nano-note>"),
            KeywordExample("<style>.", "card", " {}</style>", kind: .cssSelector),
            KeywordExample("<style>p { ", "color", ": red; }</style>", kind: .cssProperty),
            KeywordExample("<style>", "@media", " print {}</style>", kind: .cssKeyword),
            KeywordExample("<style>p { ", "display", ": block; }</style>", kind: .cssProperty),
            KeywordExample("<style>p { color: red ", "!important", "; }</style>", kind: .cssKeyword),
            KeywordExample("<style>p { color: ", "var", "(--ink); }</style>", kind: .cssValue)
        ]

    // XML 1.0 declaration and DTD vocabulary.
    private static let xml: [KeywordExample] = words("""
        CDATA ENTITIES ID IDREF IDREFS NMTOKEN NMTOKENS
        """, before: "<!ATTLIST root field ", after: " #REQUIRED>") + [
        KeywordExample("<!ATTLIST root name CDATA ", "#IMPLIED", ">"),
        KeywordExample("<!ATTLIST root name CDATA ", "#REQUIRED", ">"),
        KeywordExample("<!ELEMENT root ", "ANY", ">"),
        KeywordExample("<!ELEMENT root ", "EMPTY", ">"),
        KeywordExample("<![", "IGNORE", "[<!ELEMENT root ANY>]]>"),
        KeywordExample("<![", "INCLUDE", "[<!ELEMENT root ANY>]]>"),
        KeywordExample("<?xml version=\"1.0\" ", "encoding", "=\"UTF-8\"?>"),
        KeywordExample("<?xml version=\"1.0\" ", "standalone", "=\"yes\"?>"),
        KeywordExample("<?xml ", "version", "=\"1.0\"?>"),
        KeywordExample("<?", "xml", " version=\"1.0\"?>"),
        KeywordExample("<!ATTLIST root name CDATA ", "#FIXED", " \"test\">"),
        KeywordExample("<!ELEMENT root (", "#PCDATA", ")>"),
        KeywordExample("<!", "ATTLIST", " root id ID #REQUIRED>"),
        KeywordExample("<!", "DOCTYPE", " root>"),
        KeywordExample("<!", "ELEMENT", " root ANY>"),
        KeywordExample("<!", "ENTITY", " item \"value\">"),
        KeywordExample("<!ENTITY file SYSTEM \"img.png\" ", "NDATA", " png>"),
        KeywordExample("<!", "NOTATION", " png SYSTEM \"image/png\">"),
        KeywordExample("<!DOCTYPE root ", "PUBLIC", " \"ID\" \"doc.dtd\">"),
        KeywordExample("<!DOCTYPE root ", "SYSTEM", " \"doc.dtd\">")
    ]

    private static let xmlAdditional: [KeywordExample] =
        words("label xml:lang xmlns:ns name xmlns", before: "<item ", after: "=\"text\"/>") +
        words("_item café item ns:widget", before: "<", after: "/>") + [
            KeywordExample("<?", "catalog", " version=\"1\"?>")
        ]
}
