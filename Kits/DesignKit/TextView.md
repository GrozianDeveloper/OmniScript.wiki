View for showing advanced content:
```Article
Some AttributedText (which supports: links, custom behaviors, colors, different languages including left-to-right & right-to-left and more): ...
.... image ....
video ..
.. map ....
---
map, image, image, video
---
```

## Plugins
To create New plugin Read: [[TextView Template Plugin]]
Behavior changes via plugins, for easy code reuse

- one plugin can inherit multiple types
- in ViewModel store each type separately to increase processing speed, so each Plugin type will be efficient, quick & small resource footprint print
  - 1 add method - add this plugin to all related variables (eg adding plugin supports Tap & Hover → adds to tapPlugins & hoverPlugins)
  - 1 remove method - remove this plugin from all variables

### Plugin Types:
- [ ] SelectionMenuPlugin: Adds buttons to SelectionMenu (when user selecting text - `TextView` asks this plugins for building SelectionMenu - if no SelectionMenuPlugins = no menu)
- [ ] SelectionPlugin: When user selecting text. For example: customize selection behavior for the attribute
- [ ] TapPlugin: Called when TextView tapped on AttributedText, items...). For example: user taps on link → shows self sizing popover on top of the text (tapped by the user)
- [ ] HoverPlugin: called when cursor / finger hovers on top of the AttributedText, items... For Example: user hovered his cursor on top of the link → shows self sizing popover on top of the text
- [ ] EditPlugin: When user edits matches (plugin it self validates matches). For example: when user writes "@" → selection popover shows (if user continues writting eg "@Gosp" → popover continuously handles writing updates) → user selects popover item (for example creates link); or when user selected text & then entered "@" to him shown popover → creates link to the item (to selected popover item)
## Supported Features
- Customization of colors and fonts
- Selection behaviors (languages right-to-left, left-to-right)
- Dynamic Types (Text-font autosizing)
- Anchored annotations 
-  Display line numbers
-  Display invisible characters
-  Toggle line wrapping on and off
-  Adjust the height of lines
-  Multi-cursor editing
-  Search/Replace the text
-  Spelling and Grammar
-  Dictation
-  Smooth scrolling of long content
-  Advance Content:
  -  Attributed Text
  -  Videos (Youtube, RuTube)
  -  Images
  -  Maps
  -  Custom Views


## ViewBridges (Views backing up this `TextView`)
(this ViewBridges are only for UI & UX; so all logic shared in ViewModel, view bridges just present & interact on platforms)
- iOS, iPadOS, MacOS: [SSTextView](https://github.com/krzyzanowskim/STTextView)
- Android (via Skip Lite): [ComposeTextEditor](https://github.com/Darkrock-Studios/ComposeTextEditor)



# TextView

**Requested features are the first-order goal** — every file below exists to serve
the feature list, not the other way around. The implementation-status table further
down is the source of truth for what's fully wired vs. scaffolded; update it whenever
you close a gap.

**Platforms:** iOS, iPadOS, macOS (via STTextView), Android via Skip Lite (via
ComposeTextEditor). iPadOS shares iOS's `UIViewRepresentable` bridge (Swift reports
`os(iOS)` for both) — the only iPadOS-specific code is pointer/hover wiring, since a
trackpad, mouse, or hovering Apple Pencil can produce hover events there that a plain
iPhone session never will.

**Split:** everything selection/tap/hover/edit/annotation-driven (menus, popovers,
positioning, plugin dispatch) is plain SwiftUI in `TextView.swift` / `TextViewModel.swift`
/ `PluginTypes.swift` / `PluginRegistry.swift`. Skip Lite transpiles that once for all
platforms. The only platform-specific code is capturing native input (selection, taps,
hover, keystrokes) and converting rects into TextView's local coordinate space.

- `AppleTextViewBridge.swift` — STTextView, one shared `STTextViewCoordinator` for
  iOS + iPadOS + macOS.
- `AndroidTextViewBridge.swift` — ComposeTextEditor via Skip's Compose interop (raw
  Kotlin, not transpiled Swift — see the note in that file). Also ships Desktop (JVM)
  and wasmJs artifacts, covering Windows/Linux/Web from the same library if you extend
  the bridge split further.

Both bridges converge on the same six calls on `TextViewModel`: `selectionChanged`,
`handleTap`, `handleHover`, `handleEdit`, `handlePaste`, plus `recomputeAnnotations`
(called automatically from `handleEdit`). Nothing downstream knows or cares which
widget produced the event.

## Plugins are platform-agnostic — enforced, not just intended

`PluginTypes.swift` and `PluginRegistry.swift` import only `SwiftUI`/`Foundation`.
No STTextView or Compose/ComposeTextEditor type appears in any plugin protocol,
input type (`TextSelectionInfo`, `TapInfo`, `HoverInfo`, `EditContext`), or output
type (`MenuAction`, `AnchoredAnnotation`). A plugin instance built once runs
unmodified on both bridges.

Two native Apple-only packages cover similar ground — **STTextView-Plugin-TextFormation**
(markdown-style auto-formatting) and **STTextView-Plugin-Annotations** (margin
warnings/success/errors). Rather than depend on them (which would make that behavior
Apple-only), this kit reimplements the same *category* of behavior as ordinary,
platform-agnostic plugins:
- `MarkdownFormattingPlugin` (`EditPlugin`) — bracket/quote auto-pairing, bulleted-list
  continuation on Return.
- `TODOAnnotationPlugin` (`AnnotationPlugin`) — example margin-warning plugin.

If you specifically need a rule from those packages that's nontrivial to reimplement,
you can still adapt them *inside* `AppleTextViewBridge.swift`, translating their output
into `handleEdit`/`recomputeAnnotations` calls — just never let their types leak into
`PluginTypes.swift`.

## Edit model — the parity-critical piece

`EditContext` is `(range, replacementText)` — a range being replaced in the text
*before* the edit, and what replaces it (empty = deletion). Deliberately the same
shape as Apple's `textView(_:shouldChangeTextIn:replacementString:)` and
ComposeTextEditor's per-edit event Flow, so `EditPlugin` (including
`GenericResourceFindingPlugin`'s "@mention" pattern and `MarkdownFormattingPlugin`)
behaves identically on both platforms with zero per-platform branching.

## Plugin system (`PluginTypes.swift` + `PluginRegistry.swift`)

Six independent protocols, one per interaction:

| Protocol            | Fires on                          | Dispatch method            |
|---------------------|------------------------------------|-----------------------------|
| `SelectionMenuPlugin` | text selected                    | `menuActions(for:)`          |
| `SelectionPlugin`     | paste/drop while text is selected | `handle(paste:at:)`          |
| `TapPlugin`           | tap on attributed text/links     | `popoverContent(for: TapInfo)` |
| `HoverPlugin`         | pointer hover (macOS always; iPadOS with trackpad/mouse/Pencil hover) | `popoverContent(for: HoverInfo)` |
| `EditPlugin`          | every keystroke (range+replacement) | `handle(_ context: EditContext)` |
| `AnnotationPlugin`    | after every edit, per block       | `annotations(for:text:)`     |

A plugin can conform to several protocols; `PluginRegistry.add(_:)` fans one instance
out into every array it belongs to, so there's exactly one add call and one remove
call regardless of how many protocols a plugin implements. Arrays are kept separate
per type on purpose — dispatch never scans a plugin that can't possibly respond.

Stateless example plugins (`CommentaryPlugin`, `PastePlugin`, `TODOAnnotationPlugin`)
can go straight into `TextViewModel(plugins:)`. Plugins that need to mutate text
(`GenericResourceFindingPlugin`, `MarkdownFormattingPlugin`) need the owning view
model, so construct them *after* the view model and register via `addPlugin`.

## Configuration (`TextViewConfiguration.swift`)

One flag per requested feature, each documented inline with which bridge implements
it and how. Status, honestly:

| Feature | Status |
|---|---|
| Colors / fonts | Full — `font`/`textColor`, applied both sides |
| Dynamic Type | Full — automatic on Apple when using system fonts; Android via `.sp` |
| RTL/LTR selection | Full — both STTextView (TextKit2) and Compose do per-run BiDi natively |
| Spelling | Full — Apple: native `continuousSpellCheckingEnabled`; Android: `composetexteditor-spellcheck` addon |
| Find/replace | Full — Apple: STTextView/NSTextFinder; Android: `composetexteditor-find` addon |
| Grammar checking, dictation, smooth scrolling | Config flags only — native OS/library behaviors already on (grammar is Apple-only) |
| Line wrapping toggle | Full on Apple; Android via ComposeTextEditor's wrap toggle (verify) or a scrolling container |
| Line height | Full — `NSParagraphStyle`/`TextStyle.lineHeight` |
| Anchored/severity annotations | Full architecture (`AnnotationPlugin` → `AnchoredAnnotation`, rendered with a severity icon in `TextView.swift`); rect-reporting wired for Apple, Android `.kt` TODO |
| Line numbers, invisible characters | Scaffolded — STTextView property names flagged to verify; ComposeTextEditor support unconfirmed |
| Multi-cursor editing | Apple only confirmed — STTextView reports multiple ranges into `TextViewModel.selections`; ComposeTextEditor unconfirmed |
| Pointer hover (`isPointerHoverEnabled`) | Wired on both bridges behind the flag; actual hit-testing left as a documented TODO (concrete APIs named: `UIHoverGestureRecognizer`/`UIPointerInteraction` on iPadOS, `NSTrackingArea` on macOS, `Modifier.onPointerEvent` on Android) |
| Advanced content (images/video/maps/custom views) | Handled by `ArticleBlockType`, unrelated to text-selection plumbing above — see "Open items" |

## Adding a behavior

Implement whichever of the six protocols fits, pass a stateless instance into
`TextViewModel(plugins:)`, or call `viewModel.addPlugin(_:)` for one that needs the
view model. No other file changes.

## Open items to verify against your Skip / library versions

1. Exact Skip Compose-interop API name/signature (`ComposeInterop` is a stand-in).
2. STTextView's exact delegate method name for `shouldChangeTextIn:replacementString:`,
   its gutter/invisible-character property names, and its point→character hit-testing
   API for `handleTap`/`handleHover` — all flagged inline in `AppleTextViewBridge.swift`.
3. `UIHoverGestureRecognizer` vs `UIPointerInteraction` — pick one for the iPadOS pointer
   wiring; both give equivalent data.
4. ComposeTextEditor's `TextEditorState` API for: multi-selection, line numbers,
   invisible characters, and its built-in "suggestions menu" (check whether it can
   directly host `GenericResourceFindingPlugin`'s popover).
5. Compound block layouts (`map, image, image, video` row) — add a `.row([ArticleBlockType])`
   case to `ArticleBlockType` and branch on it wherever non-text blocks render; out of
   scope of the plugin plumbing above.
6. `ComposeInterop.kt` itself — wraps ComposeTextEditor's editor composable +
   `TextEditorState`, applies `TextViewConfiguration` (wiring the find/spellcheck addons
   directly), collects its edit-event Flow into `onEdit` (shaped as `(range, replacement)`
   to match Apple), and reports every rect in the same coordinate space TextView expects.
