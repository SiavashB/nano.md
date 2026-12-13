<p align="center">
  <img src="website/nano-md-icon.png" alt="nano.md app icon" width="80" height="80">
</p>

<h1 align="center">nano.md</h1>

<p align="center">
  A small, free, native Markdown reader and editor for macOS.
</p>

<p align="center">
  <a href="https://github.com/SiavashB/nano.md/releases/latest"><img alt="Latest stable release" src="https://img.shields.io/github/v/release/SiavashB/nano.md?label=release"></a>
  <a href="LICENSE"><img alt="License: SUL-1.0" src="https://img.shields.io/badge/license-SUL--1.0-blue"></a>
  <a href="https://github.com/SiavashB/nano.md/actions/workflows/ci.yml"><img alt="Build" src="https://img.shields.io/github/actions/workflow/status/SiavashB/nano.md/ci.yml?branch=main&amp;label=build"></a>
</p>

<p align="center">
  <a href="docs/images/nano-md-dark.png"><img src="docs/images/nano-md-dark.png" alt="nano.md displaying a SKILL.md file in Nano Dark, with a front-matter panel, code block, and table" width="800"></a>
</p>

<p align="center">
  <sub>SKILL.md in Nano Dark. The pictured UTF-8 footer label has since been replaced by Feedback.</sub>
</p>

## Download

**[Download nano.md 1.3.2 for Apple Silicon](https://github.com/SiavashB/nano.md/releases/download/v1.3.2/nano.md-v1.3.2-arm64.dmg)** · [Release notes and checksum](https://github.com/SiavashB/nano.md/releases/tag/v1.3.2) · [Website](https://nano.thirdeyeds.com/)

Build 31 · **2.61 MB DMG download**

Open the DMG, drag `NanoMD.app` onto the **Applications** shortcut, then eject the disk image. The DMG is Developer ID signed and notarized.

Requires Apple Silicon and macOS 15.0 or later.

> [View the Mac App Store listing](https://apps.apple.com/us/app/nano-md/id6826107962).

## Why nano.md

- **Small and native.** Built with SwiftUI and AppKit.
- **Read and edit ordinary Markdown.** Open README files, notes, `AGENTS.md`, and `SKILL.md`. Switch between formatted reading and source editing with Command-R or Control-R. The document header shows the folder path so you can tell identically named files apart.
- **Native Find.** Search in Read or Edit with Command-F, then move between matches with Command-G.
- **Readable front matter.** Leading YAML metadata appears in a compact panel, while Edit keeps the original text.
- **Local and free.** No account, subscription, or paid tier. The Mac app has no telemetry or network entitlement and does not load remote resources. See the [privacy policy](https://nano.thirdeyeds.com/privacy).
- **Your preferred appearance.** Choose Nano Dark, Linen Light, or follow the system setting. Pick a reading font with the native macOS font panel; Monaco is the default.

<a id="reading-and-editing"></a>
<a id="appearance"></a>
<a id="markdown-support"></a>

## Using nano.md

Open `.md` or `.markdown` files with Command-O or Finder's **Open With** menu. Existing files start in Read; new documents (Command-N) start in Edit. Saving and undo use the macOS document system.

Label a Markdown code block with its language, such as `bash` or `css`, to highlight the keywords for that language. Blocks without a label use basic highlighting. Use `text` or `plaintext` to leave a block uncolored.

Open plain text and source files alongside Markdown. Swift, Python, JavaScript, TypeScript (including TSX), Bash, CSS, and other supported source files up to 1 MiB use the same syntax colors in Read and Edit. In CSS, blue selectors and purple property names help you scan a rule.

nano.md offers to become the default Markdown app on first launch, before opening the automatic file chooser. Choose **Make Default**, or **Not Now** to dismiss the offer without being asked again. After a successful first-launch default-app change, the file chooser opens if no document is already open. Users who already have nano.md as their default, and later launches, use the usual file chooser. The same default-app action remains available from **nano.md > Make Default Handler of .md files…**. macOS may ask you to confirm the change.

Use **nano.md > Font Settings > Choose Font…** to choose any font face available through macOS's native font panel. Monaco is the default. The reading preference applies across windows and persists across launches; headings retain their hierarchy and code stays monospaced. **nano.md > Font Settings > Use Default Font** restores Monaco. This changes presentation without changing Markdown source.

Choose **nano.md > Rate nano.md…** to open the App Store review page. The app opens it only when you choose this menu item; there are no automatic rating prompts. About includes a plain-English license summary and a link to the full terms.

Switch Read/Edit with Command-R, Control-R, the toolbar, the footer button, or View > Edit/Read. Choose System, Light (Linen Light), or Dark (Nano Dark) from View > Appearance or the toolbar. Appearance applies to all windows and persists across launches.

Switching to Edit places the caret near the selected reader text, or near the top of the visible content when scrolled, and focuses the editor. On a supported trackpad, force-click text in Read to start editing near that location.

Find text in either mode with Command-F. Read searches displayed text; Edit searches Markdown source. Find appears over the document header, below the system toolbar, and highlights matches as you type. Command-G moves to the next match, Shift-Command-G to the previous match, and Escape closes the bar.

The reader supports headings, paragraphs, emphasis, lists, quotes, code blocks, pipe tables, HTTP/HTTPS links, `~~strikethrough~~` (including combinations with bold, italics, inline code, or links), and a selectable panel for leading YAML front matter. Metadata values stay literal; the app does not interpret YAML.

Files must be valid UTF-8. Saving preserves the loaded BOM and existing line endings; new files use UTF-8 without a BOM and LF. Inserted line breaks follow the file's first existing line ending, while pasted text keeps its own. Smart quotes, autocorrect, and automatic substitutions are disabled.

## Current limitations

- Images appear as text placeholders.
- CommonMark/GFM support is partial: HTML stays literal, task lists are noninteractive, and relative links, anchors, and non-web URL schemes do not navigate.
- In Markdown, reader-to-editor positioning is approximate where rendered text or layouts differ. Returning to Read resets the Markdown reader’s selection and scroll. Undo/redo requires editor focus.
- Markdown documents over 1 MiB or beyond complexity limits fall back to selectable source.
- Apple Silicon only; no Intel build or Quick Look extension.

Remaining save-error, input-method, external-conflict, and recovery checks are tracked in [issue #11](https://github.com/SiavashB/nano.md/issues/11); broader interaction and accessibility checks are in [issue #13](https://github.com/SiavashB/nano.md/issues/13). Use the [bug report form](https://github.com/SiavashB/nano.md/issues/new?template=bug_report.yml) or [Feedback](https://nano.thirdeyeds.com/feedback) for ordinary problems. Feedback opens email options in your browser; you review and send the message through your own account. Report security vulnerabilities [privately](SECURITY.md).

## Build

For local development, use Xcode 27.1, Swift 6 language mode, and Apple Silicon. CI and release builds currently use Xcode 26.6 on GitHub’s `macos-26` runner. Open `NanoMD.xcodeproj`, select the `NanoMD` scheme, and run. For unsigned compilation from the repository root:

```sh
xcodebuild \
  -project NanoMD.xcodeproj \
  -scheme NanoMD \
  -configuration Debug \
  -destination 'platform=macOS,arch=arm64' \
  -derivedDataPath "$PWD/Temp/DerivedData" \
  -clonedSourcePackagesDirPath "$PWD/Temp/SourcePackages" \
  -packageCachePath "$PWD/Temp/PackageCache" \
  -onlyUsePackageVersionsFromResolvedFile \
  ARCHS=arm64 CODE_SIGNING_ALLOWED=NO \
  build
```

For a Release build, use `-configuration Release` and add `ENABLE_CODE_COVERAGE=NO` to apply the setting to app and package targets.

CI compiles Debug and Release and runs the `NanoMDTests` regression suite. The tests cover file-byte preservation, front matter, Markdown parsing and limits, allowed link destinations, and syntax highlighting in source files and Markdown code blocks. See [Contributing](CONTRIBUTING.md#automated-tests) to run them locally. These checks do not establish signing, UI behavior, or minimum-OS runtime compatibility.

## Contributing

See [Contributing](CONTRIBUTING.md) for development and validation, [GitHub Issues](https://github.com/SiavashB/nano.md/issues) for open work, and [GitHub Releases](https://github.com/SiavashB/nano.md/releases) for release notes.

## License

**Sustainable Use License 1.0**

Free for personal use and internal business use. You can fork, modify, and contribute improvements. You may share the app or code only for free, non-commercial purposes. You can’t sell it—even modified, rebranded, or bundled into another product.

[Read the full license](LICENSE). *This is a summary. Full terms apply.*

The current nano.md source is source-available under this license.

The app bundles its license and [third-party notices](NanoMD/Resources/ThirdPartyNotices.txt). Third-party components retain their own licenses.

Permissions already granted under MIT for earlier versions remain in effect.
