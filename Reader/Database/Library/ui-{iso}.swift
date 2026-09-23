// ui-{iso}.sqlite. One interface language.
// Each stored property documents Description, Technical, Example, Use, and From.

/// Which interface language this file is. SQLite `meta` in `ui-{iso}.sqlite`.
class InterfaceMeta {
    /// Description: Interface language.
    /// Technical: TEXT PRIMARY KEY. ISO 639-1. Matches the filename: `en` ↔ `ui-en.sqlite`.
    /// Example: `en`.
    /// Use: Confirm the attached file is the language the reader picked.
    /// From: The `ui-{iso}` filename. Not a STEP column.
    let language: String
}

/// Book title and short label in one interface language.
class BookName {
    /// Description: Shelf number.
    /// Technical: INTEGER PRIMARY KEY → `Book.id`. A missing row falls back to `ui-en`, then to `Book.abbreviation`.
    /// Example: `69` for John.
    /// Use: Localized picker.
    /// From: Book.id for this shelf number.
    let book_id: Book.ID
    /// Description: The book's name in this language.
    /// Technical: TEXT NOT NULL.
    /// Example: `John`, `Іван`, `От Иоанна`.
    /// Use: Picker and headers.
    /// From: Translated catalog name. English names are not a STEP column.
    let name: String
    /// Description: Short label in this language. Shortcuts accept this plus `Book.abbreviation`.
    /// Technical: TEXT NOT NULL.
    /// Example: `Jhn` in English, `Ін` in Ukrainian.
    /// Use: Localized references and the shortcut parser.
    /// From: Translated short label. English defaults to STEPBible README abbreviations.
    let abbreviation: String
}

/// Interlinear gloss for one original word, in one interface language.
class WordGloss {
    /// Description: Which original token.
    /// Technical: INTEGER PRIMARY KEY → `OriginalWord.id`.
    /// Example: Gen 1:1 word 1.
    /// Use: Gloss under that token.
    /// From: OriginalWord.id for this token.
    let word_id: OriginalWord.ID
    /// Description: Short meaning of this word in this verse.
    /// Technical: TEXT NOT NULL. English comes from TAGNT/TAHOT. Another language is a translation of those glosses. Conjoined tokens read the anchor's gloss.
    /// Example: `in beginning`.
    /// Use: Interlinear line.
    /// From: TAGNT col 3 English translation, or TAHOT col 4 Translation. TAGNT col 9 is the Spanish gloss. Other languages translate that gloss.
    let gloss: String
}

/// Dictionary gloss and article in one interface language.
class LexiconText {
    /// Description: Which dictionary sense.
    /// Technical: INTEGER PRIMARY KEY → `LexiconEntry.id`.
    /// Example: The row for ἀγάπη.
    /// Use: Popover body and meaning search.
    /// From: LexiconEntry.id for this sense.
    let lexicon_entry_id: LexiconEntry.ID
    /// Description: One-word default meaning, outside any single verse.
    /// Technical: TEXT NOT NULL. FTS column.
    /// Example: `love` in `ui-en`, `любовь` in `ui-ru`.
    /// Use: Lexicon list and meaning search.
    /// From: TBESG/TBESH col 7 Gloss. Other languages translate that gloss.
    let gloss: String
    /// Description: The longer dictionary article.
    /// Technical: TEXT NOT NULL. HTML. `ref` tags become verse chips. FTS uses a plain-text copy. `ui-en` holds Abbott-Smith and abridged BDB.
    /// Example: A short HTML paragraph for ἀγάπη.
    /// Use: Lexicon section of word details.
    /// From: TBESG/TBESH col 8 Definition. Other languages translate that article.
    let definition_html: String
}

/// Grammar sentences in one interface language.
class MorphText {
    /// Description: Which grammar code.
    /// Technical: INTEGER PRIMARY KEY → `MorphCode.id`.
    /// Example: The row for `V-AAI-3S`.
    /// Use: Popover grammar sentences.
    /// From: MorphCode.id for this code.
    let morph_code_id: MorphCode.ID
    /// Description: The parse written in grammar words.
    /// Technical: TEXT NOT NULL.
    /// Example: `Verb, aorist, active, indicative, 3rd person, singular`.
    /// Use: Advanced grammar toggle.
    /// From: TEGMC/TEHMC grammatical label, the study-mode sentence.
    let plain_label: String
    /// Description: One everyday sentence for what the grammar means.
    /// Technical: TEXT NOT NULL.
    /// Example: `an action that happened, done by someone being talked about`.
    /// Use: Default grammar line.
    /// From: TEGMC/TEHMC one-line semantic gloss, the lay sentence.
    let plain_gloss: String
}

/// Biography in one interface language.
class ProperNounText {
    /// Description: Who.
    /// Technical: INTEGER PRIMARY KEY → `ProperNoun.id`.
    /// Example: Moses.
    /// Use: Name screen.
    /// From: ProperNoun.id for this TIPNR header.
    let proper_noun_id: ProperNoun.ID
    /// Description: One line: role and era.
    /// Technical: TEXT NOT NULL.
    /// Example: `prophet who led Israel out of Egypt`.
    /// Use: Line under the name.
    /// From: TIPNR header col 2 Description.
    let description: String
    /// Description: People-group of the father, when TIPNR has one.
    /// Technical: TEXT NOT NULL. Empty if none.
    /// Example: `Levi`, or empty for a place.
    /// Use: Fact line.
    /// From: TIPNR header col 7 Tribe/Nation of father.
    let tribe_nation: String
    /// Description: One paragraph.
    /// Technical: TEXT NOT NULL. HTML `br` and `ref`, as in TIPNR.
    /// Example: The Moses summary paragraph.
    /// Use: Medium writeup.
    /// From: TIPNR header col 8 Summary description.
    let summary_html: String
    /// Description: Man, woman, or kind of place, in this language.
    /// Technical: TEXT NOT NULL. `ProperNoun.category` stays the coarse token.
    /// Example: `man`, `woman`, `city`.
    /// Use: Subtitle chip.
    /// From: TIPNR header col 9 Type.
    let type_label: String
    /// Description: A few words, for a chip.
    /// Technical: TEXT NOT NULL.
    /// Example: `lawgiver`.
    /// Use: Popover chip.
    /// From: TIPNR `@Briefest`.
    let briefest: String
    /// Description: One sentence.
    /// Technical: TEXT NOT NULL.
    /// Example: One sentence on Moses.
    /// Use: First expansion.
    /// From: TIPNR `@Brief`.
    let brief: String
    /// Description: One short paragraph.
    /// Technical: TEXT NOT NULL.
    /// Example: The short Moses biography.
    /// Use: Second expansion.
    /// From: TIPNR `@Short`.
    let short: String
    /// Description: The long writeup.
    /// Technical: TEXT NOT NULL. TIPNR `@Article` in `ui-en`. This is prose about a person, not an app article table.
    /// Example: The long Moses article.
    /// Use: Last expansion, opened on purpose.
    /// From: TIPNR `@Article`.
    let article: String
}

/// Familiar name for one spelling, in one interface language.
class NameText {
    /// Description: Which spelling.
    /// Technical: INTEGER PRIMARY KEY → `ProperNounName.id`.
    /// Example: The Greek spelling of Peter.
    /// Use: Label for that spelling.
    /// From: ProperNounName.id for this spelling.
    let proper_noun_name_id: ProperNounName.ID
    /// Description: The familiar name in this language. `ui-en` is the ESV-style name from TIPNR.
    /// Technical: TEXT NOT NULL.
    /// Example: `Moses`, `Моисей`, `Мойсей`.
    /// Use: Name lists and also-called.
    /// From: TIPNR sub-record col 4 Translated name. Other languages translate that name.
    let translated_name: String
}

/// Footnote text for one numbering rule, in one interface language.
class VersificationText {
    /// Description: Which alignment rule.
    /// Technical: INTEGER PRIMARY KEY → `VersificationMapping.id`.
    /// Example: The Gen 2:25 rule.
    /// Use: Footnote body.
    /// From: VersificationMapping.id for this TVTMS row.
    let mapping_id: VersificationMapping.ID
    /// Description: Footnote template. `%...%` is a slot the app fills.
    /// Technical: TEXT NOT NULL. Empty if the source has no template.
    /// Example: `%As in most Bibles%`.
    /// Use: Footnote when the reader asks why numbers differ.
    /// From: TVTMS col 6 Reversification Note.
    let reversification_note: String
    /// Description: Short note next to the verse number.
    /// Technical: TEXT NOT NULL. Empty if none.
    /// Example: `2:25b–3:1 in most Bibles`.
    /// Use: Superscript badge text.
    /// From: TVTMS col 7 Versification Note.
    let versification_note: String
    /// Description: One line listing Hebrew, Latin, and Greek numbers.
    /// Technical: TEXT NOT NULL. Empty if TVTMS has no ancient-version cell. Labels are in this language.
    /// Example: `Hebrew=2:25 • Latin=2:25 • Greek=2:25 / 3:1a`.
    /// Use: Study footnote.
    /// From: TVTMS col 8 Ancient Versions.
    let ancient_versions: String
}

extension InterfaceMeta {
    init(language: String) {
        self.language = language
    }
}

extension BookName {
    init(book_id: Book.ID, name: String, abbreviation: String) {
        self.book_id = book_id
        self.name = name
        self.abbreviation = abbreviation
    }
}

extension WordGloss {
    init(word_id: OriginalWord.ID, gloss: String) {
        self.word_id = word_id
        self.gloss = gloss
    }
}

extension LexiconText {
    init(lexicon_entry_id: LexiconEntry.ID, gloss: String, definition_html: String) {
        self.lexicon_entry_id = lexicon_entry_id
        self.gloss = gloss
        self.definition_html = definition_html
    }
}

extension MorphText {
    init(morph_code_id: MorphCode.ID, plain_label: String, plain_gloss: String) {
        self.morph_code_id = morph_code_id
        self.plain_label = plain_label
        self.plain_gloss = plain_gloss
    }
}

extension ProperNounText {
    init(proper_noun_id: ProperNoun.ID, description: String, tribe_nation: String, summary_html: String, type_label: String, briefest: String, brief: String, short: String, article: String) {
        self.proper_noun_id = proper_noun_id
        self.description = description
        self.tribe_nation = tribe_nation
        self.summary_html = summary_html
        self.type_label = type_label
        self.briefest = briefest
        self.brief = brief
        self.short = short
        self.article = article
    }
}

extension NameText {
    init(proper_noun_name_id: ProperNounName.ID, translated_name: String) {
        self.proper_noun_name_id = proper_noun_name_id
        self.translated_name = translated_name
    }
}

extension VersificationText {
    init(mapping_id: VersificationMapping.ID, reversification_note: String, versification_note: String, ancient_versions: String) {
        self.mapping_id = mapping_id
        self.reversification_note = reversification_note
        self.versification_note = versification_note
        self.ancient_versions = ancient_versions
    }
}
