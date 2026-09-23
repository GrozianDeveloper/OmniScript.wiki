// tr-{code}.sqlite. One Bible edition.
// Each stored property documents Description, Technical, Example, Use, and From.

/// The one description row for a Bible edition. SQLite `meta` in `tr-{code}.sqlite`.
class TranslationMeta {
    /// Description: Short id of this edition.
    /// Technical: TEXT PRIMARY KEY. Matches the filename: KJV ↔ `tr-kjv.sqlite`.
    /// Example: `KJV`.
    /// Use: Picker id. Setting for which Bible is open.
    /// From: Chosen when the edition is packed. Not a STEP column.
    let code: String
    /// Description: Language of the verse sentences. Can differ from the interface language.
    /// Technical: TEXT NOT NULL. ISO 639-1.
    /// Example: `en`.
    /// Use: Font, hyphenation, and search language.
    /// From: Chosen when the edition is packed. Not a STEP column.
    let language: String
    /// Description: Full name on the picker, in the edition's own language.
    /// Technical: TEXT NOT NULL. Stored here so a new edition does not rewrite core.
    /// Example: `King James Version`.
    /// Use: Picker title.
    /// From: Chosen when the edition is packed. Not a STEP column.
    let name: String
    /// Description: Dot on a line from word-for-word to thought-for-thought.
    /// Technical: INTEGER NOT NULL, 0 through 100. Chosen when the edition is packed, not computed from STEP. VoiceOver bands: 0–33, 34–66, 67–100.
    /// Example: `15` for a formal translation, `90` for a paraphrase.
    /// Use: Picker indicator.
    /// From: Chosen when the edition is packed. Not a STEP column.
    let method_scale: Int
    /// Description: One line under the name.
    /// Technical: TEXT NOT NULL.
    /// Example: `1611 English, formal`.
    /// Use: Picker subtitle.
    /// From: Chosen when the edition is packed. Not a STEP column.
    let short_description: String
    /// Description: Which verse-number tradition this edition follows.
    /// Technical: TEXT NOT NULL. Equals `VersificationMapping.source_type`, or `standard` when numbers already match KJV/NRSV.
    /// Example: `standard`.
    /// Use: Comparison, step 2.
    /// From: Set to a TVTMS col 1 SourceType, or `standard`.
    let versification_tradition: String
    /// Description: Rights line for this text.
    /// Technical: TEXT NOT NULL. Empty when no notice is required beyond the STEP credit.
    /// Example: Empty for a public-domain notice handled elsewhere, or a one-line copyright.
    /// Use: Licenses screen, when this file is installed.
    /// From: Chosen when the edition is packed. Not a STEP column.
    let license_note: String
}

/// This edition's sentence for one standard verse. SQLite `verses` in `tr-{code}.sqlite`.
class TranslationVerse {
    /// Description: The same verse number core uses.
    /// Technical: INTEGER PRIMARY KEY → `Verse.id`. A missing row means this edition has no text there.
    /// Example: `690030160` for John 3:16.
    /// Use: Chapter text, search results, comparison.
    /// From: Same computed id as Verse.id. The edition text is aligned to that ref.
    let verse_id: Verse.ID
    /// Description: The verse sentence. No Strong codes in the string.
    /// Technical: TEXT NOT NULL. FTS5 table `verses_fts` on this column, this file only.
    /// Example: `For God so loved the world...`
    /// Use: Reading screen and in-edition search.
    /// From: The published edition's verse. Not a STEP column.
    let text: String
}

extension TranslationMeta {
    init(code: String, language: String, name: String, method_scale: Int, short_description: String, versification_tradition: String, license_note: String) {
        self.code = code
        self.language = language
        self.name = name
        self.method_scale = method_scale
        self.short_description = short_description
        self.versification_tradition = versification_tradition
        self.license_note = license_note
    }
}

extension TranslationVerse {
    init(verse_id: Verse.ID, text: String) {
        self.verse_id = verse_id
        self.text = text
    }
}
