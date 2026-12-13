nonisolated final class CSSHighlighter: CodeBlockHighlighter {
    override class var fenceTags: [String] { ["css"] }

    // CSS-wide keywords and literal value names from the standard MDN CSS property grammars.
    // Unrecognized identifiers such as user-defined animation names stay plain in values.
    private static let valueKeywords: Set<Substring> = Set("""
        inherit initial revert revert-layer revert-rule unset
        -infinity a98-rgb absolute accentcolor accentcolortext accumulate activeborder activecaption
        activetext add after alias aliceblue all all-petite-caps all-scroll all-small-caps allow-discrete
        allow-end alpha alphabetic alternate alternate-reverse always anchor-center antiquewhite any
        anywhere appworkspace aqua aquamarine arcs at auto auto-add auto-fill auto-fit auto-flow
        auto-phrase avoid avoid-column avoid-page avoid-region azure background backwards balance bar
        baseline before beige bevel bidi-override bisque black blanchedalmond blink block blue blueviolet
        bold bolder border-area border-box both both-edges bottom break-all break-spaces break-word brown
        burlywood butt button buttonborder buttonface buttonhighlight buttonshadow buttontext cadetblue
        canvas canvastext cap cap-height capitalize caption captiontext cell center central ch-width
        chartreuse checkbox chocolate circle clip clone close-quote closest-corner closest-side col-resize
        collapse color color-burn color-dodge column column-reverse common-ligatures compact condensed
        consistent constrained contain content content-block-size content-box content-height
        content-inline-size content-width contents context-fill context-menu context-stroke contextual
        copy coral cornflowerblue cornsilk cover crimson crisp-edges crispedges crosshair currentcolor
        cursive cyan dark darkblue darkcyan darken darkgoldenrod darkgray darkgreen darkgrey darkkhaki
        darkmagenta darkolivegreen darkorange darkorchid darkred darksalmon darkseagreen darkslateblue
        darkslategray darkslategrey darkturquoise darkviolet dashed decreasing deeppink deepskyblue
        default dense diagonal-fractions difference digits dimgray dimgrey discretionary-ligatures
        display-p3 display-p3-linear dodgerblue dot dotted double double-circle e e-resize each-line ease
        ease-in ease-in-out ease-out economy ellipse ellipsis embed emoji end entry entry-crossing evenodd
        ew-resize ex ex-height exact exclude exclusion exit exit-crossing expanded extra-condensed
        extra-expanded fangsong fantasy farthest-corner farthest-side field fieldtext fill fill-box filled
        firebrick first fit-content fixed fixed-position flat flex flex-end flex-flow flex-start
        flex-visual flip floralwhite flow flow-root force-end forestgreen forwards from from-font
        from-image fuchsia full-size-kana full-width gainsboro geometricprecision ghostwhite gold
        goldenrod grab grabbing grammar-error gray graytext green greenyellow grey grid grid-columns
        grid-order grid-rows groove grow hanging hard-light height help hidden hide highlight
        highlighttext historical-forms historical-ligatures honeydew horizontal horizontal-tb hotpink hsl
        hue hwb ic-height ic-width icon ideographic ideographic-ink in inactiveborder inactivecaption
        inactivecaptiontext increasing indianred indigo inert infinite infinity infobackground infotext
        inline inline-block inline-end inline-flex inline-grid inline-list-item inline-size inline-start
        inline-table inset inside inter-character inter-word intersect isolate isolate-override italic
        ivory jis04 jis78 jis83 jis90 jump-both jump-end jump-none jump-start justify keep-all khaki lab
        large larger last lavender lavenderblush lawngreen layout lch left legacy lemonchiffon light
        lightblue lightcoral lightcyan lighten lighter lightgoldenrodyellow lightgray lightgreen lightgrey
        lightpink lightsalmon lightseagreen lightskyblue lightslategray lightslategrey lightsteelblue
        lightyellow lime limegreen line-through linear linearrgb linen lining-nums linktext list-item
        listbox local longer loose lowercase ltr luminance luminosity magenta mandatory manipulation
        manual margin-box mark markers marktext maroon match-element match-parent match-source math
        math-auto mathematical max-content medium mediumaquamarine mediumblue mediumorchid mediumpurple
        mediumseagreen mediumslateblue mediumspringgreen mediumturquoise mediumvioletred menu menulist
        menulist-button menutext message-box meter middle midnightblue min-content mintcream mistyrose
        miter miter-clip mixed moccasin monospace move multiply n-resize nan navajowhite navy ne-resize
        nearest nesw-resize no-clip no-close-quote no-common-ligatures no-contextual
        no-discretionary-ligatures no-drop no-historical-ligatures no-limit no-open-quote no-repeat
        non-rotation non-scaling-size non-scaling-stroke none nonzero normal not-allowed notch nowrap
        ns-resize number nw-resize nwse-resize oblique off oklab oklch oldlace oldstyle-nums olive
        olivedrab on only open open-quote optimizelegibility optimizespeed orange orangered orchid ordinal
        outset outside over overlay overline padding-box page paint painted palegoldenrod palegreen
        paleturquoise palevioletred pan-down pan-left pan-right pan-up pan-x pan-y papayawhip pause paused
        peachpuff per-line per-line-all peru petite-caps pi pinch-zoom pink pixelated plaintext play
        play-backwards play-forwards play-once plum plus-darker plus-lighter pointer position powderblue
        pre pre-line pre-wrap preserve preserve-3d preserve-breaks preserve-parent-color preserve-spaces
        pretty progress progress-bar prophoto-rgb proportional-nums proportional-width proximity purple
        radio raw-string rebeccapurple rec2020 recto red region relative repeat repeat-x repeat-y replace
        replay reset reverse ridge right root rosybrown round row row-resize row-reverse royalblue rtl
        ruby ruby-base ruby-base-container ruby-text ruby-text-container run-in running s-resize
        saddlebrown safe salmon sandybrown sans-serif saturation scale-down scoop screen scroll
        scroll-position scroll-state scrollbar se-resize seagreen searchfield seashell selecteditem
        selecteditemtext self self-block self-end self-inline self-start semi-condensed semi-expanded
        separate serif sesame shorter show shrink sides sideways sideways-lr sideways-rl sienna silver
        simplified size skyblue slashed-zero slateblue slategray slategrey slice small small-caps
        small-caption smaller smooth snow soft-light solid source-order space space-around space-between
        space-evenly span spelling-error springgreen square squircle srgb srgb-linear stable
        stacked-fractions standard start static status-bar steelblue step-end step-start sticky stretch
        strict stroke stroke-box style sub subgrid subtract super sw-resize system-ui table table-caption
        table-cell table-column table-column-group table-footer-group table-header-group table-row
        table-row-group tabular-nums tan teal text text-after-edge text-before-edge text-bottom text-top
        textarea textfield thick thin thistle threeddarkshadow threedface threedhighlight
        threedlightshadow threedshadow titling-caps to tomato top traditional transparent triangle
        trim-both trim-end trim-start turquoise ui-monospace ui-rounded ui-sans-serif ui-serif
        ultra-condensed ultra-expanded under underline underscore unicase unicode unsafe uppercase upright
        verso vertical vertical-lr vertical-rl vertical-text view-box violet visible visiblefill
        visiblepainted visiblestroke visitedtext w-resize wait wavy weight wheat white whitesmoke width
        window windowframe windowtext wrap wrap-reverse x x-end x-large x-small x-start xx-large xx-small
        xxx-large xyz xyz-d50 xyz-d65 y y-end y-start yellow yellowgreen z zoom-in zoom-out
        """.split(whereSeparator: \.isWhitespace))

    private enum Context { case selector, attribute, attributeValue, property, value, condition }

    // A grouping rule such as @media contains more selectors. A style rule contains declarations.
    private var blocks: [Context] = []
    private var context = Context.selector
    private var atRuleBody: Context?
    private var pendingImportant = false

    override func languageToken(depth: Int) -> Kind? {
        if let comment = blockComment() { return comment }
        if let quote = simpleQuote() { return quote }
        guard let first = remaining.first else { return nil }
        if (first.isNumber || ".+-".contains(first)), consumeNumber() { return .cssNumber }
        switch first {
        case "{":
            context = atRuleBody ?? .property
            blocks.append(context)
            atRuleBody = nil
        case "}":
            _ = blocks.popLast()
            fallthrough
        case ";":
            context = blocks.last ?? .selector
            atRuleBody = nil
        case ")":
            if atRuleBody != nil { context = .condition }
        case "&":
            context = .selector
        case "[" where context == .selector || context == .property:
            context = .attribute
        case "=" where context == .attribute:
            context = .attributeValue
        case "]" where context == .attribute || context == .attributeValue:
            context = .selector
        case ":":
            if context == .property || context == .condition { context = .value }
        case "!":
            let tail = remaining.dropFirst()
            let priority = Self.skippingTrivia(tail).prefix(while: Self.isNameCharacter)
            if priority.lowercased() == "important" {
                // Leave intervening comments for blockComment() to color separately.
                pendingImportant = tail[..<priority.startIndex].contains("/")
                remaining = pendingImportant ? tail : remaining[priority.endIndex...]
                return .cssKeyword
            }
        case "@", "#", ".":
            let tail = remaining.dropFirst()
            guard let next = tail.first, Self.isNameCharacter(next) || next == "\\" else { break }
            // Leave the selector name for the next token. A hex color keeps its leading hash.
            if first == "." || (first == "#" && context != .value) {
                context = .selector
                break
            }
            remaining = tail
            let name = consumeName()
            if first == "#" {
                return [3, 4, 6, 8].contains(name.count) && name.allSatisfy(\.isHexDigit) ? .cssNumber : .cssValue
            }
            switch name.lowercased() {
            case "media", "supports", "container", "layer", "scope", "starting-style", "keyframes":
                atRuleBody = blocks.last ?? .selector
            default:
                atRuleBody = .property
            }
            context = .condition
            return .cssKeyword
        default:
            guard Self.isNameCharacter(first) || first == "\\" else { return nil }
            if first == "-", remaining.dropFirst().first.map(Self.isNameCharacter) != true,
               !remaining.hasPrefix("-\\") { return nil }
            let name = consumeName()
            if pendingImportant {
                pendingImportant = false
                return .cssKeyword
            }
            if context != .selector && name.hasPrefix("--") { return context == .value ? .cssValue : .cssProperty }
            if remaining.first == "(" {
                if name.lowercased() == "url" {
                    let argument = remaining.dropFirst().drop(while: \.isWhitespace)
                    if argument.first != "\"" && argument.first != "'" {
                        // An unquoted URL is a single CSS token, including any slashes or hashes.
                        remaining = argument
                        while let character = remaining.first {
                            remaining.removeFirst()
                            if character == ")" { break }
                            if character == "\\" { remaining = remaining.dropFirst() }
                        }
                        return .quotedText
                    }
                }
                return context == .selector ? .cssSelector : .cssValue
            }
            switch context {
            case .selector:
                return .cssSelector
            case .attribute:
                return .cssProperty
            case .attributeValue:
                return .cssValue
            case .condition:
                return Self.skippingTrivia(remaining).first == ":" ? .cssProperty : .cssValue
            case .property:
                if Self.skippingTrivia(remaining).first == ":" { return .cssProperty }
                context = .selector
                return .cssSelector
            case .value:
                return Self.valueKeywords.contains(name.lowercased()[...]) ? .cssValue : nil
            }
        }
        remaining.removeFirst()
        return .symbol
    }

    // Keep the sign, decimal part and unit together, without consuming a class selector's dot.
    private func consumeNumber() -> Bool {
        var tail = remaining
        if tail.first == "+" || tail.first == "-" { tail = tail.dropFirst() }
        let digits = tail.prefix(while: \.isNumber)
        tail = tail[digits.endIndex...]
        if tail.first == ".", tail.dropFirst().first?.isNumber == true {
            tail = tail.dropFirst().drop(while: \.isNumber)
        } else if digits.isEmpty {
            return false
        }
        remaining = tail
        if !take("%") { _ = consumeName() }
        return true
    }

    private static func skippingTrivia(_ input: Substring) -> Substring {
        var tail = input.drop(while: \.isWhitespace)
        while tail.hasPrefix("/*"), let end = tail.dropFirst(2).firstRange(of: "*/")?.upperBound {
            tail = tail[end...].drop(while: \.isWhitespace)
        }
        return tail
    }

    private static func isNameCharacter(_ character: Character) -> Bool {
        !character.isASCII || character.isLetter || character.isNumber || character == "-" || character == "_"
    }

    private func consumeName() -> Substring {
        let start = remaining.startIndex
        while let first = remaining.first {
            if Self.isNameCharacter(first) {
                remaining.removeFirst()
            } else if take("\\") {
                guard let escaped = remaining.first, !escaped.isNewline else { break }
                let hex = remaining.prefix(6).prefix(while: { $0.isASCII && $0.isHexDigit })
                if hex.isEmpty {
                    remaining.removeFirst()
                } else {
                    remaining = remaining[hex.endIndex...]
                    if remaining.first?.isWhitespace == true { remaining.removeFirst() }
                }
            } else {
                break
            }
        }
        return source[start..<remaining.startIndex]
    }
}
