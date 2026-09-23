// core.sqlite. Foreign keys are `Type.ID`, not nested objects.
// Each stored property documents Description, Technical, Example, Use, and From.

enum BookSection: Int {
    /// Description: Hebrew Bible.
    /// Technical: Stored as 0.
    /// Example: Genesis.
    /// Use: Picker filter.
    /// From: STEPBible README, Bible reference abbreviations, group OT.
    case ot = 0
    /// Description: Apocrypha.
    /// Technical: Stored as 1.
    /// Example: Tobit.
    /// Use: Picker filter.
    /// From: STEPBible README, Bible reference abbreviations, group Apoc.
    case apoc = 1
    /// Description: Alternate manuscript.
    /// Technical: Stored as 2.
    /// Example: `JsA`.
    /// Use: Picker filter.
    /// From: STEPBible README, Bible reference abbreviations, group Alternate MSS.
    case alt = 2
    /// Description: New Testament.
    /// Technical: Stored as 3.
    /// Example: `Jhn`.
    /// Use: Picker filter.
    /// From: STEPBible README, Bible reference abbreviations, group NT.
    case nt = 3
}

/// Whether core has original-language tokens for a book.
enum OriginalCorpus: Int {
    /// Description: TAHOT Hebrew text is present.
    /// Technical: Stored as 0.
    /// Example: Genesis.
    /// Use: Interlinear can open.
    /// From: Book is in a TAHOT file. Not its own column.
    case hebrew = 0
    /// Description: TAGNT Greek text is present.
    /// Technical: Stored as 1.
    /// Example: `Jhn`.
    /// Use: Interlinear can open.
    /// From: Book is in a TAGNT file. Not its own column.
    case greek = 1
    /// Description: No original tokens yet. A translation file may still have the verse text.
    /// Technical: Stored as 2.
    /// Example: Tobit.
    /// Use: Interlinear hides itself.
    /// From: Book is in neither TAGNT nor TAHOT.
    case none = 2
}

/// Language of an original token, lexicon row, or grammar code.
enum SourceLanguage: Int {
    /// Description: Hebrew.
    /// Technical: Stored as 0.
    /// Example: `בְּרֵאשִׁ֖ית`.
    /// Use: Hebrew font, Hebrew lexicon.
    /// From: Token or row comes from TAHOT or TBESH or TEHMC.
    case hebrew = 0
    /// Description: Greek.
    /// Technical: Stored as 1.
    /// Example: `Βίβλος`.
    /// Use: Greek font, Greek lexicon.
    /// From: Token or row comes from TAGNT or TBESG or TEGMC.
    case greek = 1
    /// Description: Aramaic token in the same word table. Lexicon rows stay Hebrew.
    /// Technical: Stored as 2.
    /// Example: An Aramaic sentence in Daniel.
    /// Use: Font and direction for that token.
    /// From: Marked inside TAHOT. Not a separate column.
    case aramaic = 2
}

/// Person, place, both, or other named thing.
enum ProperNounCategory: String {
    /// Description: A person.
    /// Technical: Stored as `person`.
    /// Example: Moses.
    /// Use: Family map includes this node.
    /// From: TIPNR header `$========== PERSON(s)`.
    case person
    /// Description: A place.
    /// Technical: Stored as `place`.
    /// Example: Jerusalem.
    /// Use: Name screen. Hidden on the family map unless the filter asks for places.
    /// From: TIPNR header `$========== PLACE(s)`.
    case place
    /// Description: A name used as both a person and a place.
    /// Technical: Stored as `place_person`.
    /// Example: Israel, when TIPNR marks it this way.
    /// Use: Icon on the name screen.
    /// From: TIPNR header `$========== PLACE+PERSON`.
    case placePerson = "place_person"
    /// Description: A named thing that is neither a person nor a place.
    /// Technical: Stored as `other`.
    /// Example: A title TIPNR files under OTHER.
    /// Use: Name screen.
    /// From: TIPNR header `$========== OTHER`.
    case other
}

/// Individual spelling, or the group called by that name.
enum NameSignificance: String {
    /// Description: The name used for the individual.
    /// Technical: Stored as `named`. TIPNR `– Named`.
    /// Example: Herod the man.
    /// Use: Name screen.
    /// From: TIPNR sub-record col 1 Significance, value Named.
    case named
    /// Description: The group called by that name.
    /// Technical: Stored as `group`. TIPNR `– Group`.
    /// Example: Herodians.
    /// Use: Name screen can mark a collective use.
    /// From: TIPNR sub-record col 1 Significance, value Group.
    case group
}

/// One family-map edge.
enum RelationType: String {
    /// Description: Father.
    /// Technical: Stored as `parent_male`.
    /// Example: Abraham toward Isaac.
    /// Use: Walk up the family map.
    /// From: TIPNR header col 3 Parents Male+Female, the father.
    case parentMale = "parent_male"
    /// Description: Mother.
    /// Technical: Stored as `parent_female`.
    /// Example: Sarah toward Isaac.
    /// Use: Walk up the family map.
    /// From: TIPNR header col 3 Parents Male+Female, the mother.
    case parentFemale = "parent_female"
    /// Description: Sibling.
    /// Technical: Stored as `sibling`.
    /// Example: Moses and Aaron.
    /// Use: Branch filter keeps this edge.
    /// From: TIPNR header col 4 Siblings.
    case sibling
    /// Description: Spouse or partner.
    /// Technical: Stored as `partner`.
    /// Example: David and Bathsheba.
    /// Use: Family map.
    /// From: TIPNR header col 5 Partners.
    case partner
    /// Description: Child.
    /// Technical: Stored as `offspring`.
    /// Example: Isaac from Abraham.
    /// Use: Branch filter keeps this edge.
    /// From: TIPNR header col 6 Offspring.
    case offspring
}

/// TIPNR marker when "parent" is not a direct parent.
enum RelationQualifier: String {
    /// Description: Ancestor of a descended group.
    /// Technical: Stored as `descended`. TIPNR `(d)`.
    /// Example: A nation descended from a named ancestor.
    /// Use: Map label.
    /// From: TIPNR header col 3 marker `(d)`.
    case descended
    /// Description: Ancestor, not the immediate parent.
    /// Technical: Stored as `ancestor`. TIPNR `(a)`.
    /// Example: A grandfather listed in the parents column.
    /// Use: Map says ancestor instead of father.
    /// From: TIPNR header col 3 marker `(a)`.
    case ancestor
    /// Description: Founder.
    /// Technical: Stored as `founder`. TIPNR `(f)`.
    /// Example: Founder of a people.
    /// Use: Map label.
    /// From: TIPNR header col 3 marker `(f)`.
    case founder
}

/// What to do when the other edition's verse numbers differ.
enum VersificationAction: String {
    /// Description: Same verse.
    /// Technical: Stored as `keep`.
    /// Example: A verse whose numbers already match.
    /// Use: Comparison shows one row.
    /// From: TVTMS col 4 Action, `Keep verse`.
    case keep
    /// Description: Show a different number.
    /// Technical: Stored as `renumber`.
    /// Example: Gen 2:25 beside Gen 3:1.
    /// Use: Comparison badge.
    /// From: TVTMS col 4 Action, `Renumber verse`.
    case renumber
    /// Description: Several source verses become one standard verse.
    /// Technical: Stored as `merge`.
    /// Example: A Malachi verse joined from two numbers.
    /// Use: One column spans several rows.
    /// From: TVTMS col 4 Action, `Merge verse`.
    case merge
    /// Description: One source span is stitched onto one standard verse.
    /// Technical: Stored as `concatenation`.
    /// Example: A Psalm line joined to the next number.
    /// Use: One column spans several rows.
    /// From: TVTMS col 4 Action, `Concatenation`.
    case concatenation
}

/// How important a versification footnote is.
enum NoteClass: String {
    /// Description: The reader should see this note.
    /// Technical: Stored as `necessary`. TVTMS `Nec.`
    /// Example: A Psalm renumber readers will notice.
    /// Use: Footnote filter, always available.
    /// From: TVTMS col 5 NoteMarker, `Nec.`.
    case necessary
    /// Description: Show when footnotes are on.
    /// Technical: Stored as `optional`. TVTMS `Opt.`
    /// Example: A minor alternate number.
    /// Use: Footnote filter.
    /// From: TVTMS col 5 NoteMarker, `Opt.`.
    case optional
    /// Description: Study toggle only.
    /// Technical: Stored as `academic`. TVTMS `Acd.`
    /// Example: A manuscript numbering note.
    /// Use: Footnote filter.
    /// From: TVTMS col 5 NoteMarker, `Acd.`.
    case academic
}

/// Shelf order and the STEP abbreviation for every writing.
class Book: Identifiable {
    /// Description: Shelf number. Order is the catalog in library-db.md.
    /// Technical: INTEGER PRIMARY KEY. Referenced by `Verse.book_id` and `BookName.book_id`.
    /// Example: `1` Genesis, `69` John, `92` Revelation.
    /// Use: Book picker, shortcuts, verse id.
    /// From: Assigned shelf number in library-db.md. Not a STEP column.
    let id: Int
    /// Description: STEP reference code. OT and NT are the first three letters, except Jdg, Sng, Ezk, Jol, Nam, Mrk, Jhn, Php, Phm, Jas, 1Jn, 2Jn, 3Jn. Apocrypha and alternate manuscripts use their own STEP codes.
    /// Technical: TEXT NOT NULL UNIQUE.
    /// Example: `Jhn`, `Ezk`, `1Sa`, `EsG`.
    /// Use: Shortcuts and import. The picker shows this until a UI file supplies a local short label.
    /// From: STEPBible README, Bible reference abbreviations.
    let abbreviation: String
    /// Description: Which part of the shelf this writing is.
    /// Technical: INTEGER NOT NULL. 0 = ot, 1 = apoc, 2 = alt, 3 = nt.
    /// Example: `.ot` Genesis, `.apoc` Tobit, `.alt` `JsA`, `.nt` `Jhn`.
    /// Use: Picker filters.
    /// From: Which README group the abbreviation is in: OT, Apoc, Alternate MSS, NT.
    let section: BookSection
    /// Description: Whether core contains original-language tokens for this book.
    /// Technical: INTEGER NOT NULL. 0 = hebrew (TAHOT), 1 = greek (TAGNT), 2 = none yet. A translation file may still have the verse text.
    /// Example: `.hebrew` Genesis, `.greek` `Jhn`, `.none` Tobit.
    /// Use: Interlinear hides itself when this is `.none`.
    /// From: TAHOT file → hebrew, TAGNT file → greek, otherwise none.
    let original_corpus: OriginalCorpus
    /// Description: How many chapters the scroller offers.
    /// Technical: INTEGER NOT NULL. Highest `Verse.chapter` for this book, written at build.
    /// Example: `150` on Psalms, `1` on Obadiah.
    /// Use: Chapter picker and next-chapter bounds.
    /// From: Highest chapter parsed from TAGNT/TAHOT col 1 ref, or from the edition text.
    let chapter_count: Int
}

/// One standard (KJV/NRSV) verse. Every edition uses this id.
class Verse: Identifiable {
    /// Description: Universal verse number.
    /// Technical: INTEGER PRIMARY KEY. `book_id * 10000000 + chapter * 10000 + verse * 10 + subverse`. Same value as `TranslationVerse.verse_id`.
    /// Example: Gen 1:1 `10010010`, Gen 2:25b `10020252`, Psa 119:176 `191191760`, Jhn 3:16 `690030160`.
    /// Use: Join key for text, original words, names, and versification.
    /// From: Computed from the ref in TAGNT/TAHOT col 1, or TVTMS col 2 SourceRef / col 3 StandardRef.
    let id: Int
    /// Description: Which writing.
    /// Technical: INTEGER NOT NULL → `Book.id`.
    /// Example: `69` for John.
    /// Use: Title after a search hit or a shortcut.
    /// From: Book code inside TAGNT/TAHOT col 1, or TVTMS col 2/col 3, mapped through Book.abbreviation.
    let book_id: Book.ID
    /// Description: Chapter inside the book.
    /// Technical: INTEGER NOT NULL, 1-based.
    /// Example: `3` in John 3, `119` in Psalm 119.
    /// Use: Load a chapter with `book_id` + `chapter`.
    /// From: Chapter inside TAGNT/TAHOT col 1, or TVTMS col 2 SourceRef / col 3 StandardRef.
    let chapter: Int
    /// Description: Verse inside the chapter.
    /// Technical: INTEGER NOT NULL, 1-based.
    /// Example: `16` in John 3:16, `176` in Psalm 119:176.
    /// Use: Verse number on the page and in shortcuts.
    /// From: Verse inside TAGNT/TAHOT col 1, or TVTMS col 2 SourceRef / col 3 StandardRef.
    let verse: Int
    /// Description: Split inside one verse number. Most verses are whole.
    /// Technical: INTEGER NOT NULL. 0 = whole, 1 = a, 2 = b.
    /// Example: `0` on John 3:16, `2` on Gen 2:25b.
    /// Use: Show `25b` only when this is not 0.
    /// From: TVTMS `!a` / `!b` on col 2 SourceRef or col 3 StandardRef. 0 when the ref has no suffix.
    let subverse: Int
}

/// One Hebrew, Aramaic, or Greek token. The reader's gloss is `WordGloss`.
class OriginalWord: Identifiable {
    /// Description: This token's number.
    /// Technical: INTEGER PRIMARY KEY. Stable across builds, assigned in `(verse_id, word_index)` order, so a UI gloss file keeps matching.
    /// Example: The first word of Gen 1:1, then the first word of Matt 1:1.
    /// Use: `WordGloss.word_id` and the morpheme parent.
    /// From: Assigned at build in `(verse_id, word_index)` order. Not a STEP column.
    let id: Int
    /// Description: Standard verse this token sits in.
    /// Technical: INTEGER NOT NULL → `Verse.id`. Unique with `word_index`.
    /// Example: `10010010` Gen 1:1, `690030160` John 3:16.
    /// Use: Interlinear for the open chapter. Jump from a word back to the verse.
    /// From: TAGNT col 1 Word & Type ref, or TAHOT col 1 Eng (Heb) Ref & Type.
    let verse_id: Verse.ID
    /// Description: Position in the verse, starting at 1. Matches STEP `#01`, `#02`.
    /// Technical: INTEGER NOT NULL.
    /// Example: `1` first word, `2` second word.
    /// Use: Tap target. Chip order left to right.
    /// From: TAGNT col 1 `#01`, or TAHOT col 1 `#01`.
    let word_index: Int
    /// Description: Which original language this token is.
    /// Technical: INTEGER NOT NULL. 0 = Hebrew, 1 = Greek, 2 = Aramaic (still in this table).
    /// Example: `.hebrew` `בְּרֵאשִׁ֖ית`, `.greek` `Βίβλος`, `.aramaic` in Daniel.
    /// Use: Font and direction. Hebrew vs Greek lexicon.
    /// From: TAGNT file → greek, TAHOT file → hebrew, Aramaic spans inside TAHOT → aramaic.
    let language: SourceLanguage
    /// Description: The word as written, with vowels or accents.
    /// Technical: TEXT NOT NULL. TAGNT Greek, or the pointed Hebrew half of TAHOT column 2.
    /// Example: `בְּרֵאשִׁ֖ית`.
    /// Use: Interlinear original line. Does not change with interface language.
    /// From: TAGNT col 2 Greek (the script). TAHOT col 2 Hebrew (the script in parentheses).
    let surface_text: String
    /// Description: The same word in Latin letters.
    /// Technical: TEXT NOT NULL. One form per build (TAHOT syllables may keep dots).
    /// Example: `bereshit`.
    /// Use: Line under the headword in the word popover.
    /// From: TAGNT col 2 Greek (the Latin in parentheses). TAHOT col 2 / col 3 Transliteration.
    let transliteration: String
    /// Description: Which printed Greek New Testaments include this exact word. Hebrew stays 0 (one Leningrad text).
    /// Technical: INTEGER NOT NULL. Bits: 1 NA28, 2 NA27, 4 Tyndale, 8 SBL, 16 WH, 32 Tregelles, 64 TR, 128 Byz.
    /// Example: `255` all eight, `0` Hebrew.
    /// Use: Transparency toggle. Fade the word when the chosen edition's bit is off.
    /// From: TAGNT col 6 editions. Hebrew rows have no edition list.
    let editions_bitmask: Int
    /// Description: Translators supplied a word the original sentence does not have.
    /// Technical: INTEGER NOT NULL. 0 = the token exists in Hebrew or Greek. 1 = placeholder so the columns still line up.
    /// Example: `0` on `Βίβλος`, `1` on an inserted "is".
    /// Use: Italic or underline. Separate switch from the edition bitmask.
    /// From: No TAGNT/TAHOT token for this gloss slot. Not a named STEP column.
    let added_for_readability: Int
    /// Description: Several tokens share one meaning. 0 means this token's gloss is its own.
    /// Technical: INTEGER NOT NULL. When not 0, the `word_index` of the group's first token in this verse. Members share the anchor's UI gloss.
    /// Example: `0` an ordinary word, `1` on both tokens of an idiom that starts at word 1.
    /// Use: One gloss under an idiom.
    /// From: TAGNT col 11 Conjoin word. TAHOT col 11 Conjoin word.
    let conjoin_word_index: Int
}

/// Prefix, root, or suffix of one token.
class OriginalWordMorpheme: Identifiable {
    /// Description: This piece's number.
    /// Technical: INTEGER PRIMARY KEY.
    /// Example: The "in" prefix of Gen 1:1 word 1, then its "beginning" root.
    /// Use: Popover chip.
    /// From: Assigned at build, one row per `/` piece. Not a STEP column.
    let id: Int
    /// Description: The whole token.
    /// Technical: INTEGER NOT NULL → `OriginalWord.id`. Unique with `morpheme_index`.
    /// Example: Both pieces of `בְּרֵאשִׁ֖ית` share one `word_id`.
    /// Use: Load chips for the tapped word.
    /// From: The TAGNT/TAHOT word row this piece was split from.
    let word_id: OriginalWord.ID
    /// Description: Order of pieces inside the word.
    /// Technical: INTEGER NOT NULL, 0-based. 0 prefix or the only piece, then root, then suffix.
    /// Example: `0` Hebrew "in", `1` Hebrew "beginning", `0` the only piece of a Greek word.
    /// Use: Chip order.
    /// From: Order of `/` pieces in TAHOT col 5 and col 6. TAGNT is one piece from col 4.
    let morpheme_index: Int
    /// Description: Which dictionary sense this piece is.
    /// Technical: INTEGER NOT NULL → `LexiconEntry.id`. Indexed for meaning search.
    /// Example: The row for ἀγάπη, or for βίβλος `G0976`.
    /// Use: Word details, meaning search, name detection.
    /// From: TAGNT col 4 dStrongs (before `=`). TAHOT col 5 dStrongs, one segment. Joins TBESG/TBESH.
    let lexicon_entry_id: LexiconEntry.ID
    /// Description: Grammar parse of this piece.
    /// Technical: INTEGER NOT NULL → `MorphCode.id`.
    /// Example: The row for `V-AAI-3S`, or for `N-NSF`.
    /// Use: Grammar block of the popover.
    /// From: TAGNT col 4 Grammar (after `=`). TAHOT col 6 Grammar, one segment. Joins TEGMC/TEHMC Code.
    let morph_code_id: MorphCode.ID
}

/// Dictionary identity. The paragraph the reader sees is `LexiconText`.
class LexiconEntry: Identifiable {
    /// Description: One sense of one word.
    /// Technical: INTEGER PRIMARY KEY. Screens store this, not a bare Strong number.
    /// Example: ἀγάπη as one row, and a second sense that shares the same `e_strong`.
    /// Use: Popover, lexicon browser, search.
    /// From: Assigned at build. Not a STEP column.
    let id: Int
    /// Description: Hebrew dictionary or Greek dictionary.
    /// Technical: INTEGER NOT NULL. 0 = Hebrew, 1 = Greek. Aramaic tokens still point at Hebrew lexicon rows.
    /// Example: `.greek` ἀγάπη, `.hebrew` אָהֵב.
    /// Use: Lexicon browser tabs.
    /// From: TBESG file → greek, TBESH file → hebrew.
    let language: SourceLanguage
    /// Description: Extended Strong number shared by every sense of that headword.
    /// Technical: TEXT NOT NULL. Indexed, not unique. Several rows may share one `e_strong`.
    /// Example: `G26` (STEP source is padded `G0026`; stored form drops the zeros).
    /// Use: Group header in the lexicon browser.
    /// From: TBESG/TBESH col 1 eStrong#.
    let e_strong: String
    /// Description: Same headword, split when the person or the meaning differs.
    /// Technical: TEXT NOT NULL UNIQUE. Letter suffix is the split.
    /// Example: `G2264H`.
    /// Use: Join to `ProperNounName.d_strong` so the tap hits the right person.
    /// From: TBESG/TBESH col 2 Tag relation, the dStrong before `=`.
    let d_strong: String
    /// Description: One number for one person across every spelling, or the same as `d_strong` for an ordinary word.
    /// Technical: TEXT NOT NULL. Indexed. Matches `ProperNoun.u_strong`.
    /// Example: `G26` for ἀγάπη, one number covering Simon / Peter / Cephas.
    /// Use: Name screen. Family graph joins on this, not on the English name.
    /// From: TBESG/TBESH col 3 uStrong.
    let u_strong: String
    /// Description: Set when this row is another meaning of a main entry.
    /// Technical: INTEGER NULL → `LexiconEntry.id`. Empty on the main entry.
    /// Example: `nil` on `H0157G`, the child `H0157H` points at `H0157G`.
    /// Use: Lexicon browser nests senses under the parent.
    /// From: TBESG/TBESH col 2 Tag relation, when the cell says `a Meaning of`.
    let parent_id: LexiconEntry.ID?
    /// Description: Dictionary form in Hebrew or Greek letters.
    /// Technical: TEXT NOT NULL.
    /// Example: `ἀγάπη`.
    /// Use: Popover title. Stays when the interface language changes.
    /// From: TBESG col 4 Greek. TBESH col 4 Hebrew.
    let headword: String
    /// Description: Dictionary form in Latin letters.
    /// Technical: TEXT NOT NULL.
    /// Example: `agapē`.
    /// Use: Popover subtitle.
    /// From: TBESG/TBESH col 5 Transliteration.
    let transliteration: String
    /// Description: Short grammar tag from the lexicon, not the full parse of one verse.
    /// Technical: INTEGER NULL → `MorphCode.id`. Empty only when the source row has no grammar tag.
    /// Example: The row for `G:N-F`, or `nil` when the source has no tag.
    /// Use: Small grammar chip on the lexicon row.
    /// From: TBESG/TBESH col 6 Grammar, joined to TEGMC/TEHMC brief code.
    let brief_morph_code_id: MorphCode.ID?
}

/// One grammar code. Sentences live in `MorphText`.
class MorphCode: Identifiable {
    /// Description: This parse's number.
    /// Technical: INTEGER PRIMARY KEY.
    /// Example: The row for `V-AAI-3S`.
    /// Use: Morphemes, lexicon, and `MorphText` point here.
    /// From: Assigned at build, one row per code. Not a STEP column.
    let id: Int
    /// Description: Hebrew code system or Greek code system.
    /// Technical: INTEGER NOT NULL. Unique with `code`. 0 = Hebrew or Aramaic, 1 = Greek.
    /// Example: `.greek` `V-AAI-3S`, `.hebrew` `Ncfsa`.
    /// Use: Do not mix two codes that look alike.
    /// From: TEGMC file → greek, TEHMC file → hebrew.
    let language: SourceLanguage
    /// Description: Raw abbreviation.
    /// Technical: TEXT NOT NULL. Full parses (`V-AAI-3S`, `Ncfsa`) and brief lexicon tags (`G:N-F`, `H:V`) share this table.
    /// Example: `V-AAI-3S`.
    /// Use: Advanced popover. The line the reader can tap.
    /// From: TEGMC/TEHMC Code. Same string as TAGNT col 4 after `=`, or TAHOT col 6.
    let code: String
    /// Description: Job of the word.
    /// Technical: TEXT NOT NULL token: verb, noun, art, adj, adv, pron, prep, conj, prt, num, prefix, suffix, name, other.
    /// Example: `verb` on `V-AAI-3S`, `noun` on `N-NSF`.
    /// Use: One segment of the parse legend. The UI file translates the token.
    /// From: TEGMC/TEHMC expansion field Function.
    let function: String
    /// Description: Greek tense, or Hebrew stem. Empty when that part of speech has none.
    /// Technical: TEXT NOT NULL. Empty string if none.
    /// Example: `aorist` on `V-AAI-3S`, empty on `N-NSF`.
    /// Use: Legend segment.
    /// From: TEGMC field Tense. TEHMC field Stem.
    let tense_stem: String
    /// Description: Who does the action. Empty if the code has none.
    /// Technical: TEXT NOT NULL. Empty string if none.
    /// Example: `active` on `V-AAI-3S`, empty on a noun.
    /// Use: Legend segment.
    /// From: TEGMC/TEHMC expansion field Voice.
    let voice: String
    /// Description: Greek mood, or Hebrew form (perfect, imperfect). Empty if none.
    /// Technical: TEXT NOT NULL. Empty string if none.
    /// Example: `indicative` on `V-AAI-3S`, `perfect` on a Hebrew verb.
    /// Use: Legend segment.
    /// From: TEGMC field Mood. TEHMC field Form.
    let mood_form: String
    /// Description: First, second, or third person. Empty for nouns.
    /// Technical: TEXT NOT NULL. `1`, `2`, `3`, or empty.
    /// Example: `3` on `V-AAI-3S`, empty on `N-NSF`.
    /// Use: Legend segment.
    /// From: TEGMC/TEHMC expansion field Person.
    let person: String
    /// Description: One, or more than one.
    /// Technical: TEXT NOT NULL. `sg`, `pl`, or empty.
    /// Example: `sg` on `V-AAI-3S`, empty on a prefix that has no number.
    /// Use: Legend segment.
    /// From: TEGMC/TEHMC expansion field Number.
    let number: String
    /// Description: Masculine, feminine, or common. Empty when the code does not mark it.
    /// Technical: TEXT NOT NULL. `m`, `f`, `c`, or empty.
    /// Example: `f` on `N-NSF`, empty on `V-AAI-3S`.
    /// Use: Legend segment. Hidden when empty.
    /// From: TEHMC expansion field Gender. Empty on Greek codes that do not mark it.
    let gender: String
}

/// One person, place, or other named thing. Writeups are `ProperNounText`.
class ProperNoun: Identifiable {
    /// Description: This person or place inside the app.
    /// Technical: INTEGER PRIMARY KEY.
    /// Example: Moses, one Herod, Jerusalem.
    /// Use: Family-map node. UI text key.
    /// From: Assigned at build, one row per TIPNR header. Not a STEP column.
    let id: Int
    /// Description: Person, place, both, or other.
    /// Technical: TEXT NOT NULL. `person`, `place`, `place_person`, `other`.
    /// Example: `.person` Moses, `.place` Jerusalem.
    /// Use: Icon. The family map shows people unless the filter asks for places.
    /// From: TIPNR header line: PERSON(s), PLACE(s), PLACE+PERSON, OTHER.
    let category: ProperNounCategory
    /// Description: STEP's label for this individual, used at import. Not the name on screen.
    /// Technical: TEXT NOT NULL. Form `Name@FirstRef`, without the Strong suffix.
    /// Example: `Moses@Exo.2.1`.
    /// Use: Import identity. The screen title comes from the UI file.
    /// From: TIPNR header col 1 UnifiedName, the part before `=`.
    let unified_name: String
    /// Description: Unified Strong number shared with the lexicon.
    /// Technical: TEXT NOT NULL. Indexed. Joins to `LexiconEntry.u_strong`.
    /// Example: The number shared by Simon, Peter, and Cephas.
    /// Use: From a tapped word, find the person without matching English spelling.
    /// From: TIPNR header col 1 UnifiedName=uStrong, the part after `=`.
    let u_strong: String
}

/// One spelling of a person or place.
class ProperNounName: Identifiable {
    /// Description: This spelling's number.
    /// Technical: INTEGER PRIMARY KEY.
    /// Example: Hebrew Moses, Greek Peter, Greek Cephas.
    /// Use: `NameText` and reference rows.
    /// From: Assigned at build, one row per TIPNR Named/Group line. Not a STEP column.
    let id: Int
    /// Description: Who this spelling belongs to.
    /// Technical: INTEGER NOT NULL → `ProperNoun.id`.
    /// Example: Simon, Peter, and Cephas share one `proper_noun_id`.
    /// Use: Every verse for this person is the union of all spellings.
    /// From: The TIPNR header this `– Named` / `– Group` line sits under.
    let proper_noun_id: ProperNoun.ID
    /// Description: The individual, or the group called by that name.
    /// Technical: TEXT NOT NULL. `named`, or `group`.
    /// Example: `.named` Herod the man, `.group` Herodians.
    /// Use: Name screen can mark a collective use.
    /// From: TIPNR sub-record col 1 Significance.
    let significance: NameSignificance
    /// Description: STEP disambiguator, usually the name plus a verse.
    /// Technical: TEXT NOT NULL.
    /// Example: `Herod@Mat.14.1`.
    /// Use: Import and debug. Not the title.
    /// From: TIPNR sub-record col 2 UniqueName.
    let unique_name: String
    /// Description: Disambiguated Strong number for this spelling.
    /// Technical: TEXT NOT NULL. Indexed.
    /// Example: `G2264H`.
    /// Use: Match the tapped morpheme's `d_strong` plus the current verse.
    /// From: TIPNR sub-record col 3 dStrong«eStrong=Heb/Grk, the dStrong.
    let d_strong: String
    /// Description: Extended Strong number before the person-letter split.
    /// Technical: TEXT NOT NULL.
    /// Example: `G2264` beside `G2264H`.
    /// Use: Lexicon cross-link.
    /// From: TIPNR sub-record col 3 dStrong«eStrong=Heb/Grk, the eStrong.
    let e_strong: String
    /// Description: How this name is spelled in Hebrew or Greek.
    /// Technical: TEXT NOT NULL.
    /// Example: `מֹשֶׁה`.
    /// Use: Original line on the name screen. The translated label is `NameText`.
    /// From: TIPNR sub-record col 3 dStrong«eStrong=Heb/Grk, the Heb/Grk spelling.
    let original_text: String
}

/// One time that spelling occurs in a verse.
class ProperNounReference: Identifiable {
    /// Description: This occurrence.
    /// Technical: INTEGER PRIMARY KEY.
    /// Example: Moses in Exod 2:1, Peter in Matt 16:18.
    /// Use: Verse list on the name screen.
    /// From: Assigned at build, one row per ref. Not a STEP column.
    let id: Int
    /// Description: Which spelling occurred.
    /// Technical: INTEGER NOT NULL → `ProperNounName.id`.
    /// Example: Hebrew Moses hits vs Greek Moses hits.
    /// Use: One spelling, or join up to the person for every spelling.
    /// From: The TIPNR `– Named` / `– Group` line these refs belong to.
    let proper_noun_name_id: ProperNounName.ID
    /// Description: Standard verse of the hit.
    /// Technical: INTEGER NOT NULL → `Verse.id`.
    /// Example: Matt 16:18 for Peter.
    /// Use: Open that verse. Family-map book filter joins here.
    /// From: TIPNR sub-record col 6 All Refs, one verse.
    let verse_id: Verse.ID
    /// Description: Which hit, when the same spelling appears twice in one verse.
    /// Technical: INTEGER NOT NULL. 0 = the only hit, 1 = first (a), 2 = second (b).
    /// Example: `0` when the verse names the person once, `2` on the second hit.
    /// Use: Highlight the right token.
    /// From: TIPNR sub-record col 6 All Refs, the `a` / `b` suffix.
    let occurrence: Int
}

/// One family link.
class ProperNounRelation: Identifiable {
    /// Description: This link.
    /// Technical: INTEGER PRIMARY KEY.
    /// Example: Abraham parent of Isaac.
    /// Use: Edge while laying out the map.
    /// From: Assigned at build, one row per name in a family column. Not a STEP column.
    let id: Int
    /// Description: The person this link starts from.
    /// Technical: INTEGER NOT NULL → `ProperNoun.id`. Each TIPNR fact is stored once, in the direction of that source column.
    /// Example: Isaac on a father link whose other end is Abraham.
    /// Use: Walk down to offspring and sideways to siblings.
    /// From: TIPNR header of the person the family columns describe.
    let proper_noun_id: ProperNoun.ID
    /// Description: The other person.
    /// Technical: INTEGER NOT NULL → `ProperNoun.id`. Indexed so walking up is as fast as walking down.
    /// Example: Abraham as Isaac's father.
    /// Use: Walk up to parents. A recursive query uses both columns.
    /// From: A name listed in TIPNR header col 3, 4, 5, or 6.
    let related_proper_noun_id: ProperNoun.ID
    /// Description: How the two are related.
    /// Technical: TEXT NOT NULL. `parent_male`, `parent_female`, `sibling`, `partner`, `offspring`.
    /// Example: `.parentMale`, `.partner`, `.offspring`.
    /// Use: Map layout. A branch filter keeps offspring and sibling.
    /// From: Which TIPNR header column the name came from: col 3, 4, 5, or 6.
    let relation_type: RelationType
    /// Description: Extra precision when parent is not a direct parent.
    /// Technical: TEXT NULL here when the relation is direct. Database stores empty, `descended`, `ancestor`, or `founder`. TIPNR `(d)`, `(a)`, `(f)`.
    /// Example: `nil` for Abraham and Isaac, `.ancestor` when TIPNR marks `(a)`.
    /// Use: The map can label ancestor instead of father.
    /// From: Suffix on a name in TIPNR header col 3 Parents: `(d)`, `(a)`, `(f)`.
    let qualifier: RelationQualifier?
}

/// How another numbering lines up with the standard verse. No row means the numbers already match.
class VersificationMapping: Identifiable {
    /// Description: This alignment rule.
    /// Technical: INTEGER PRIMARY KEY.
    /// Example: The Gen 2:25 rule, a Psalm renumber, a Malachi split.
    /// Use: `VersificationText.mapping_id`.
    /// From: Assigned at build, one row per TVTMS line. Not a STEP column.
    let id: Int
    /// Description: Which numbering tradition this row describes.
    /// Technical: TEXT NOT NULL. Must match `TranslationMeta.versification_tradition`. Indexed with `standard_verse_id`.
    /// Example: `Greek2`.
    /// Use: Comparison loads only that edition's tradition.
    /// From: TVTMS col 1 SourceType.
    let source_type: String
    /// Description: The verse id under that tradition's numbers.
    /// Technical: INTEGER NOT NULL → `Verse.id`. The id formula uses the source book, chapter, and verse, so the other number is a real verse row.
    /// Example: Gen 3:1 when the standard verse is Gen 2:25.
    /// Use: Which block to pull from the other edition.
    /// From: TVTMS col 2 SourceRef.
    let source_verse_id: Verse.ID
    /// Description: The KJV/NRSV verse this rule hangs on.
    /// Technical: INTEGER NOT NULL → `Verse.id`.
    /// Example: Gen 2:25.
    /// Use: Lock comparison columns together.
    /// From: TVTMS col 3 StandardRef.
    let standard_verse_id: Verse.ID
    /// Description: What to do when showing the other edition.
    /// Technical: TEXT NOT NULL. `keep`, `renumber`, `merge`, `concatenation`.
    /// Example: `.renumber` when verse 25 lines up with verse 1.
    /// Use: `keep` = same verse. `renumber` = a badge. `merge` and `concatenation` = one column spans several rows.
    /// From: TVTMS col 4 Action.
    let action: VersificationAction
    /// Description: How important the footnote is.
    /// Technical: TEXT NOT NULL. `necessary`, `optional`, `academic`.
    /// Example: `.necessary` for a number readers will notice.
    /// Use: Footnote filter.
    /// From: TVTMS col 5 NoteMarker, the Nec / Opt / Acd class.
    let note_class: NoteClass
    /// Description: The marker drawn next to the verse number.
    /// Technical: TEXT NOT NULL. Empty if TVTMS has no marker. The sentence is not in this column.
    /// Example: `(25)^`.
    /// Use: Badge glyph.
    /// From: TVTMS col 5 NoteMarker, the glyph such as `(25)^`.
    let note_marker: String
    /// Description: Apply this rule only when the open Bible's chapter shape matches.
    /// Technical: TEXT NOT NULL. Empty for a normal lookup. A small evaluator runs only when this is filled.
    /// Example: `Gen.2:25=Exist & Gen.2:24=Last`.
    /// Use: Rare path of the versification engine.
    /// From: TVTMS col 9 Tests.
    let tests: String
}

extension Book {
    init(id: Int, abbreviation: String, section: BookSection, original_corpus: OriginalCorpus, chapter_count: Int) {
        self.id = id
        self.abbreviation = abbreviation
        self.section = section
        self.original_corpus = original_corpus
        self.chapter_count = chapter_count
    }
}

extension Verse {
    init(id: Int, book_id: Book.ID, chapter: Int, verse: Int, subverse: Int) {
        self.id = id
        self.book_id = book_id
        self.chapter = chapter
        self.verse = verse
        self.subverse = subverse
    }
}

extension OriginalWord {
    init(id: Int, verse_id: Verse.ID, word_index: Int, language: SourceLanguage, surface_text: String, transliteration: String, editions_bitmask: Int, added_for_readability: Int, conjoin_word_index: Int) {
        self.id = id
        self.verse_id = verse_id
        self.word_index = word_index
        self.language = language
        self.surface_text = surface_text
        self.transliteration = transliteration
        self.editions_bitmask = editions_bitmask
        self.added_for_readability = added_for_readability
        self.conjoin_word_index = conjoin_word_index
    }
}

extension OriginalWordMorpheme {
    init(id: Int, word_id: OriginalWord.ID, morpheme_index: Int, lexicon_entry_id: LexiconEntry.ID, morph_code_id: MorphCode.ID) {
        self.id = id
        self.word_id = word_id
        self.morpheme_index = morpheme_index
        self.lexicon_entry_id = lexicon_entry_id
        self.morph_code_id = morph_code_id
    }
}

extension LexiconEntry {
    init(id: Int, language: SourceLanguage, e_strong: String, d_strong: String, u_strong: String, parent_id: LexiconEntry.ID?, headword: String, transliteration: String, brief_morph_code_id: MorphCode.ID?) {
        self.id = id
        self.language = language
        self.e_strong = e_strong
        self.d_strong = d_strong
        self.u_strong = u_strong
        self.parent_id = parent_id
        self.headword = headword
        self.transliteration = transliteration
        self.brief_morph_code_id = brief_morph_code_id
    }
}

extension MorphCode {
    init(id: Int, language: SourceLanguage, code: String, function: String, tense_stem: String, voice: String, mood_form: String, person: String, number: String, gender: String) {
        self.id = id
        self.language = language
        self.code = code
        self.function = function
        self.tense_stem = tense_stem
        self.voice = voice
        self.mood_form = mood_form
        self.person = person
        self.number = number
        self.gender = gender
    }
}

extension ProperNoun {
    init(id: Int, category: ProperNounCategory, unified_name: String, u_strong: String) {
        self.id = id
        self.category = category
        self.unified_name = unified_name
        self.u_strong = u_strong
    }
}

extension ProperNounName {
    init(id: Int, proper_noun_id: ProperNoun.ID, significance: NameSignificance, unique_name: String, d_strong: String, e_strong: String, original_text: String) {
        self.id = id
        self.proper_noun_id = proper_noun_id
        self.significance = significance
        self.unique_name = unique_name
        self.d_strong = d_strong
        self.e_strong = e_strong
        self.original_text = original_text
    }
}

extension ProperNounReference {
    init(id: Int, proper_noun_name_id: ProperNounName.ID, verse_id: Verse.ID, occurrence: Int) {
        self.id = id
        self.proper_noun_name_id = proper_noun_name_id
        self.verse_id = verse_id
        self.occurrence = occurrence
    }
}

extension ProperNounRelation {
    init(id: Int, proper_noun_id: ProperNoun.ID, related_proper_noun_id: ProperNoun.ID, relation_type: RelationType, qualifier: RelationQualifier?) {
        self.id = id
        self.proper_noun_id = proper_noun_id
        self.related_proper_noun_id = related_proper_noun_id
        self.relation_type = relation_type
        self.qualifier = qualifier
    }
}

extension VersificationMapping {
    init(id: Int, source_type: String, source_verse_id: Verse.ID, standard_verse_id: Verse.ID, action: VersificationAction, note_class: NoteClass, note_marker: String, tests: String) {
        self.id = id
        self.source_type = source_type
        self.source_verse_id = source_verse_id
        self.standard_verse_id = standard_verse_id
        self.action = action
        self.note_class = note_class
        self.note_marker = note_marker
        self.tests = tests
    }
}
