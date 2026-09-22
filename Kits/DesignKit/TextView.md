Example:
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
Example with link:
  - onPointerEvent(PointerEventType.Move): This Compose modifier tracks the mouse cursor continuously as it moves over the
  - editor.state.textLayoutResult: This is the engine inside compose-rich-editor that knows where every letter is drawn.
  - getOffsetForPosition(x, y): Converts the pixel coordinates of the mouse into a string index (e.g., "Cursor is at character 42").
  - annotatedString.getUrlAnnotations(...): Checks if character 42 has a URL attached to it.
- [ ] EditPlugin: When user edits matches (plugin it self validates matches). For example: when user writes "@" → selection popover shows (if user continues writting eg "@Gosp" → popover continuously handles writing updates) → user selects popover item (for example creates link); or when user selected text & then entered "@" to him shown popover → creates link to the item (to selected popover item)
maybe this can help iimplement: https://github.com/krzyzanowskim/STTextView-Plugin-TextFormation/blob/main/Sources/TextFormationPlugin/TextFormationPlugin.swift, https://github.com/krzyzanowskim/STTextView-Plugin-TextFormation/blob/main/Sources/TextFormationPlugin/STTextStoringAdapter.swift

### Plugins instances - Implementations of Plugin Types
```swift
/// User selects text & pastes url → adds link attribute. Paste or Drag & Drop
public final class PastePlugin: SelectionPlugin {
    public let allowedIteractions: Set<ContentImportValidator>
    public init(allowedIteractions: Set<ContentImportValidator> = .all) {
        self.allowedIteractions = allowedIteractions
    }
}

/// Validates importing content (eg: Is video supported)
public final class ContentImportValidator: Identifiable {
    public let id: String
    public let validate: ((Any) -> (Bool))
    /// Will setted to text if interaction = success
    public let attribute: AttributeType

    /// .video=url to video file | Validates video type & is video supported by the app
    public static let video: ContentImportInteractionValidator
    /// .image=url to image file |
    public static let image: ContentImportInteractionValidator
    /// .link=internet url |
    public static let link: ContentImportInteractionValidator
}
public extension Set<ContentImportInteractionValidator> {
    /// video, image, link
    public static let all: Set<ContentImportInteractionValidator> { [.video, .image, .link] }
}
```
```swift
/// User writes "@" → to him shown popover with list → user selects item from that list → popover adds attibute to written text
/// Every time Cursor placed on text with `findingInteraction` where `that attribute value = plugin.id`→ this plugin binds interaction
/// Example: When user's cursor in text with `findingInteraction` attirubte → `interaction: Binding<GenericResourceSelectionPluginInteraction> != nil`, when cursor goes to text without that attribute → `interaction = nil`, if cursor goes back to text with that attribute → again `interaction != nil`.
public final class GenericResourceFindingPlugin: EditPlugin, Identifiable {
    /// - Parameters:
    ///   - matchingSymbol: eg "@" or "abra-kadabra"
    ///   - interaction: Binding of what users writes after `matchingSymbol`, including symbol it self
    public init(id: String? = nil, matchingSymbol: String, interaction: Binding<GenericResourceSelectionPluginInteraction>) {
        self.id = id ?? matchingSymbol
        ...
    }
    /// Replaces interaction.text with newText
    public func replaceInteractingText(with newText: AttributedText)
    /// Removes `findingInteraction` attribute from the "text"
    /// - Parameter removeMatchingSymbol: if true - also removes `matchingSymbol`
    public func stop(removeMatchingSymbol: Bool = true)
}

public struct GenericResourceFindingPluginSettings {
    /// interaction.text.count
    let maxSymbolsInteractionText: Int
    /// By default: when user writtes `matchingSymbol`, next symbols will also have `findingInteraction`; but if any symbol of `prohibitedSymbolsInteractionText` appears in any part of the interaction.text → text after that symbol will not have `findingInteraction`attribute
    /// For example (if " " not allowed: "@interactionText nonInteractionText" - only "@interactionText" has attribute `findingInteraction`, "nonInteractionText" doesnt have; when adding " " to "@interactionText", so it will be "@inte ractionText" - only "@inte" has `findingInteraction`, attribute from "ractionText" were removed
    /// By default all spec symbols (including " ")
    let prohibitedSymbolsInteractionText: Set<>
}

@Observable
final class GenericResourceSelectionPluginInteraction {
    /// = GenericResourceSelectionPlugin.matchingSymbol
    let matchingSymbol: String
    /// Text with possible interaction.
    /// Exapmle: "@sometext" where matchingSymbol="@" & possibleInteraction="@sometext"
    var text: AttributedTextSelection
    /// Plugin which performs this interaction. Use it for `replaceInteractingText` or `stop`
    weak let plugin: GenericResourceSelectionPlugin
}
```

## Supported Features
- Customization of colors and fonts
- Selection behaviors (languages right-to-left, left-to-right)
- Dynamic Types (Text-font autosizing)
- Anchored annotations 
- [ ] Display line numbers
- [ ] Display invisible characters
- [ ] Toggle line wrapping on and off
- [ ] Adjust the height of lines
- [ ] Multi-cursor editing
- [ ] Search/Replace the text
- [ ] Spelling and Grammar
- [ ] Dictation
- [ ] Smooth scrolling of long content
- [ ] Advance Content:
  - [ ] Attributed Text
  - [ ] Videos (Youtube, RuTube)
  - [ ] Images
  - [ ] Maps
  - [ ] Custom Views

## ViewBridges (Views backing up this `TextView`)
(this ViewBridges are only for UI & UX; so all logic shared in ViewModel, view bridges just present & interact on platforms)
- iOS, MacOS: [SSTextView](https://github.com/krzyzanowskim/STTextView)
- Android (via Skip Lite):  [ComposeTextEditor](https://github.com/Darkrock-Studios/ComposeTextEditor)