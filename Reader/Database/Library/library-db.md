# Library databases

Three kinds of SQLite file. Same integer ids in every file, so a verse, word, or person lines up without copying text.


| File               | How many                 | What it holds                                                                                                               |
| ------------------ | ------------------------ | --------------------------------------------------------------------------------------------------------------------------- |
| `core.sqlite`      | 1, always installed      | Book list, standard verses, Hebrew and Greek words, lexicon structure, grammar codes, people/places graph, verse-number map |
| `tr-{code}.sqlite` | 1 per Bible edition      | That edition's verse text only (`tr-kjv`, `tr-rst`, `tr-esv`)                                                               |
| `ui-{iso}.sqlite`  | 1 per interface language | Names and explanations in that language (`ui-en`, `ui-ru`, `ui-uk`)                                                         |


Hebrew and Greek stay in `core.sqlite`. A tap on a word joins word → morpheme → lexicon → grammar in one file. Splitting them would attach a second database on every tap. A new source language (for example Ge'ez later) is another `language` value in the same tables, not a new file.

A new Bible edition is a new `tr-` file. A new interface language is a new `ui-` file. Deleting the file removes that language. `core.sqlite` stays unchanged.

Open order:

1. Open `core.sqlite` (`PRAGMA query_only = ON`).
2. `ATTACH` the interface language the reader chose (`ui-en`, then `ui-ru` after a language switch).
3. `ATTACH` the Bible edition they are reading. A comparison screen attaches a second `tr-` file beside the first.

Ids are logical keys across files. SQLite foreign keys are enforced only inside one file.

These tables are not in any library file: `articles`, `article_tags`, `article_blocks`, `tags`, `speakers`, `notes`, `bookmarks`, `highlights`.

Source rows: [STEP datasets](../../Library/STEP-datasets.md). Credit "STEP Bible" → [www.STEPBible.org](http://www.stepbible.org) on every screen that shows this data.

---



## Feature recipes

Plain step first. Column names under it.

### Open a chapter

1. Reader picks a book and chapter.
2. Load verse rows for that chapter from core.
3. Load the sentence text from the open translation file, matched by verse id.
4. If they turned on interlinear, load original words for those verse ids, then glosses from the UI file.

Columns: `books.id` → `verses.book_id` + `verses.chapter` → `tr.verses.verse_id` + `tr.verses.text`. Interlinear adds `original_words.verse_id`, `word_index`, `surface_text`, then `ui.word_glosses.gloss`.

### Switch Bible edition

1. Detach the current `tr-` file.
2. Attach the new one.
3. Read the same verse ids. Book and chapter position stay put.

Columns: `tr.meta.code`, `tr.meta.language`, `tr.meta.method_scale` (picker dot), `tr.meta.short_description` (line under the name), `tr.verses.text`.

### Switch interface language

1. Detach `ui-en` (or whichever is open).
2. Attach `ui-uk` (or the chosen language).
3. Core words and the Bible edition stay. Book names, glosses, lexicon paragraphs, grammar sentences, and people descriptions change.

Columns: `ui.book_names.name`, `ui.word_glosses.gloss`, `ui.lexicon_text`, `ui.morph_text`, `ui.proper_noun_text`, `ui.name_text`.

### Tap a word

1. Find the original word by verse id + position in the verse.
2. Load its pieces (Hebrew often has prefix + root + suffix; Greek is usually one piece).
3. For each piece, load the dictionary row and the grammar code from core.
4. Load the gloss, definition, and plain-language grammar from the UI file.
5. If the dictionary number is also a person or place, offer the name screen.

Columns in order: `original_words.verse_id`, `original_words.word_index` → `original_word_morphemes.morpheme_index`, `lexicon_entry_id`, `morph_code_id` → `lexicon_entries.headword`, `transliteration`, `d_strong` → `morph_codes.code` + slots → `ui.lexicon_text.gloss`, `definition_html` → `ui.morph_text.plain_gloss` (simple) or `plain_label` (advanced).

### Words added for readability, and edition differences

1. Interlinear row already has the original word.
2. Italic or underline when translators supplied a word with no Hebrew/Greek token.
3. A separate toggle fades words missing from the edition the reader is comparing (Greek NT only).

Columns: `original_words.added_for_readability`, `original_words.editions_bitmask`.

### Search the open Bible

1. Search the full-text index inside the open `tr-` file.
2. Show hits as verse text, jump with the verse id back to core for book and chapter.

Columns: `tr.verses.text` (FTS), `tr.verses.verse_id`, then `verses.book_id`, `chapter`, `verse`.

### Search by original meaning

1. Search lexicon gloss and definition in the UI language.
2. Collect dictionary ids.
3. In core, find every morpheme with those ids, then the word, then the verse.
4. Display the verse from the open translation, and mark the original word.

Columns: `ui.lexicon_text.gloss`, `definition_html` → `original_word_morphemes.lexicon_entry_id` → `original_words.verse_id` → `tr.verses.text`.

This finds ἀγάπη whether the open Bible says "love", "charity", or "любовь".

### Bible shortcut

1. Parse a reference (`Jhn 3:16`, `1Co 13`, `Gen.1.1`).
2. Map the book token to [`books.abbreviation`](./core.md#books-abbreviation) (STEP code) or [`ui_book_names.abbreviation`](./ui-{iso}.md#ui_book_names-abbreviation) when the label is translated.
3. Build `verse_id` and open that row.

Columns: [`abbreviation`](./core.md#books-abbreviation) → [`id`](./core.md#books-id) → [`verses.id`](./core.md#verses-id).

### Compare two editions when verse numbers differ

1. Both columns share the standard verse id.
2. Look up rows whose standard verse is this id and whose `source_type` matches the other edition's tradition.
3. `keep` — same number. `renumber` — show the other number as a badge. `merge` or `concatenation` — one column spans several verse rows.
4. Run `tests` only when that cell is filled.

Columns: `tr.meta.versification_tradition` → `versification_mappings.source_type`, `standard_verse_id`, `source_verse_id`, `action`, `tests` → `ui.versification_text` for the footnote sentence.

### Name and family

1. From the tapped word's `d_strong` / `u_strong`, find the person.
2. Confirm with the verse id, so three different Herods stay three people.
3. Show the short line, then longer writeups, from the UI file.
4. Family map walks `proper_noun_relations` up and down. Filter by book uses `proper_noun_references` → `verses`.

Columns: `lexicon_entries.u_strong` → `proper_nouns.u_strong` → `proper_noun_names` → `proper_noun_references.verse_id` → `ui.proper_noun_text.briefest` … `article` → `proper_noun_relations.relation_type`.

---

## Rules that keep the files small

1. Strong numbers and grammar codes are stored once and referenced by integer.
2. Greek edition membership is a bitmask on the word, not a join row per edition.
3. Verse ids are computed, so a translation file does not copy book, chapter, and verse.
4. Full-text search only on `tr_verses.text` and on `ui_lexicon_text` gloss + definition. One index per file.
5. No column is added per language. A language is another `ui-` file.
6. Content files open `query_only`. A rebuild replaces the file.

---

## Diagram

One map. `tr_` and `ui_` nodes live in the other files. The lines are shared ids.

Choose a node to open its table. Each attribute inside the node is a row of that table (same name). The list under the diagram links every attribute.

```mermaid
erDiagram
    BOOKS ||--o{ VERSES : "shelf contains"
    VERSES ||--o{ ORIGINAL_WORDS : "original tokens"
    ORIGINAL_WORDS ||--o{ ORIGINAL_WORD_MORPHEMES : "prefix root suffix"
    ORIGINAL_WORD_MORPHEMES }o--|| LEXICON_ENTRIES : "dictionary"
    ORIGINAL_WORD_MORPHEMES }o--|| MORPH_CODES : "grammar"
    LEXICON_ENTRIES }o--o| MORPH_CODES : "brief code"
    LEXICON_ENTRIES ||--o{ LEXICON_ENTRIES : "parent sense"
    LEXICON_ENTRIES ||--o{ PROPER_NOUNS : "same u_strong"
    PROPER_NOUNS ||--o{ PROPER_NOUN_NAMES : "spellings"
    PROPER_NOUN_NAMES ||--o{ PROPER_NOUN_REFERENCES : "verse hits"
    PROPER_NOUN_REFERENCES }o--|| VERSES : "standard verse"
    PROPER_NOUNS ||--o{ PROPER_NOUN_RELATIONS : "from person"
    PROPER_NOUNS ||--o{ PROPER_NOUN_RELATIONS : "to person"
    VERSES ||--o{ VERSIFICATION_MAPPINGS : "source numbering"
    VERSES ||--o{ VERSIFICATION_MAPPINGS : "standard numbering"
    VERSES ||--o{ TR_VERSES : "same verse_id"
    TR_META ||--o{ TR_VERSES : "this edition only"
    BOOKS ||--o{ UI_BOOK_NAMES : "display name"
    ORIGINAL_WORDS ||--o{ UI_WORD_GLOSSES : "interlinear gloss"
    LEXICON_ENTRIES ||--o{ UI_LEXICON_TEXT : "gloss and article"
    MORPH_CODES ||--o{ UI_MORPH_TEXT : "plain grammar"
    PROPER_NOUNS ||--o{ UI_PROPER_NOUN_TEXT : "biography"
    PROPER_NOUN_NAMES ||--o{ UI_NAME_TEXT : "translated name"
    VERSIFICATION_MAPPINGS ||--o{ UI_VERSIFICATION_TEXT : "footnote prose"

    BOOKS {
        int id PK "1 Gen through 92 Rev"
        text abbreviation "STEP code, Jhn Ezk EsG"
        int section "0 ot, 1 apoc, 2 alt, 3 nt"
        int original_corpus "0 hebrew, 1 greek, 2 none"
        int chapter_count "highest chapter, filled at build"
    }
    VERSES {
        int id PK "book*10000000 + chapter*10000 + verse*10 + sub"
        int book_id FK
        int chapter
        int verse
        int subverse "0 none, 1 a, 2 b"
    }
    ORIGINAL_WORDS {
        int id PK
        int verse_id FK
        int word_index "1-based, STEP #01"
        int language "0 hebrew, 1 greek, 2 aramaic"
        text surface_text "pointed or accented"
        text transliteration
        int editions_bitmask "Greek editions, 0 for Hebrew"
        int added_for_readability "0 original, 1 supplied"
        int conjoin_word_index "shared gloss group, else 0"
    }
    ORIGINAL_WORD_MORPHEMES {
        int id PK
        int word_id FK
        int morpheme_index "0 prefix, 1 root, 2 suffix"
        int lexicon_entry_id FK
        int morph_code_id FK
    }
    LEXICON_ENTRIES {
        int id PK
        int language "0 hebrew, 1 greek"
        text e_strong "G0026"
        text d_strong "G2264H"
        text u_strong "one person across spellings"
        int parent_id FK "other sense, else null"
        text headword "original script"
        text transliteration
        int brief_morph_code_id FK
    }
    MORPH_CODES {
        int id PK
        int language "0 hebrew, 1 greek"
        text code "V-AAI-3S"
        text function "verb, noun"
        text tense_stem "aorist, qal"
        text voice "active"
        text mood_form "indicative"
        text person "3"
        text number "sg"
        text gender "m f c, empty for Greek"
    }
    PROPER_NOUNS {
        int id PK
        text category "person place place_person other"
        text unified_name "STEP identity key"
        text u_strong
    }
    PROPER_NOUN_NAMES {
        int id PK
        int proper_noun_id FK
        text significance "named or group"
        text unique_name "Mary (mother of Jesus)"
        text d_strong
        text e_strong
        text original_text "Hebrew or Greek spelling"
    }
    PROPER_NOUN_REFERENCES {
        int id PK
        int proper_noun_name_id FK
        int verse_id FK
        int occurrence "0 only hit, 1 first, 2 second in verse"
    }
    PROPER_NOUN_RELATIONS {
        int id PK
        int proper_noun_id FK
        int related_proper_noun_id FK
        text relation_type "parent_male parent_female sibling partner offspring"
        text qualifier "empty, descended, ancestor, founder"
    }
    VERSIFICATION_MAPPINGS {
        int id PK
        text source_type "Greek2, Eng-KJV+Hebrew"
        int source_verse_id FK
        int standard_verse_id FK
        text action "keep renumber merge concatenation"
        text note_class "necessary optional academic"
        text note_marker "(25)^"
        text tests "empty, or a rule"
    }
    TR_META {
        text code PK "KJV, RST"
        text language "en, ru"
        text name
        int method_scale "0 word-for-word to 100 thought-for-thought"
        text short_description
        text versification_tradition "matches source_type"
        text license_note
    }
    TR_VERSES {
        int verse_id PK "same as VERSES.id"
        text text "this edition only"
    }
    UI_META {
        text language PK "en, ru, uk"
    }
    UI_BOOK_NAMES {
        int book_id PK
        text name "Genesis or Буття"
        text abbreviation "Gen or Бут"
    }
    UI_WORD_GLOSSES {
        int word_id PK
        text gloss "in beginning"
    }
    UI_LEXICON_TEXT {
        int lexicon_entry_id PK
        text gloss "love"
        text definition_html
    }
    UI_MORPH_TEXT {
        int morph_code_id PK
        text plain_label
        text plain_gloss
    }
    UI_PROPER_NOUN_TEXT {
        int proper_noun_id PK
        text description
        text tribe_nation
        text summary_html
        text type_label
        text briefest
        text brief
        text short
        text article
    }
    UI_NAME_TEXT {
        int proper_noun_name_id PK
        text translated_name "Moses or Моисей"
    }
    UI_VERSIFICATION_TEXT {
        int mapping_id PK
        text reversification_note
        text versification_note
        text ancient_versions
    }
```

Nodes. Core tables are in [core.md](./core.md). Edition tables are in [tr-{code}.md](./tr-{code}.md). Interface-language tables are in [ui-{iso}.md](./ui-{iso}.md).

- [books](./core.md#books) — `books` in `core.sqlite`. Shelf order and the STEP abbreviation for every writing. [id](./core.md#books-id) [abbreviation](./core.md#books-abbreviation) [section](./core.md#books-section) [original_corpus](./core.md#books-original_corpus) [chapter_count](./core.md#books-chapter_count)
- [verses](./core.md#verses) — `verses` in `core.sqlite`. One standard (KJV/NRSV) verse. Every edition, original word, and name hit uses this id. [id](./core.md#verses-id) [book_id](./core.md#verses-book_id) [chapter](./core.md#verses-chapter) [verse](./core.md#verses-verse) [subverse](./core.md#verses-subverse)
- [original_words](./core.md#original_words) — `original_words` in `core.sqlite`. One Hebrew, Aramaic, or Greek token. The gloss in the reader's language is ui_word_glosses, not a column here. [id](./core.md#original_words-id) [verse_id](./core.md#original_words-verse_id) [word_index](./core.md#original_words-word_index) [language](./core.md#original_words-language) [surface_text](./core.md#original_words-surface_text) [transliteration](./core.md#original_words-transliteration) [editions_bitmask](./core.md#original_words-editions_bitmask) [added_for_readability](./core.md#original_words-added_for_readability) [conjoin_word_index](./core.md#original_words-conjoin_word_index)
- [original_word_morphemes](./core.md#original_word_morphemes) — `original_word_morphemes` in `core.sqlite`. Pieces of one token. Hebrew is often prefix + root + suffix. Greek is usually one row. [id](./core.md#original_word_morphemes-id) [word_id](./core.md#original_word_morphemes-word_id) [morpheme_index](./core.md#original_word_morphemes-morpheme_index) [lexicon_entry_id](./core.md#original_word_morphemes-lexicon_entry_id) [morph_code_id](./core.md#original_word_morphemes-morph_code_id)
- [lexicon_entries](./core.md#lexicon_entries) — `lexicon_entries` in `core.sqlite`. Dictionary identity from TBESG and TBESH. The paragraph the reader sees is ui_lexicon_text. [id](./core.md#lexicon_entries-id) [language](./core.md#lexicon_entries-language) [e_strong](./core.md#lexicon_entries-e_strong) [d_strong](./core.md#lexicon_entries-d_strong) [u_strong](./core.md#lexicon_entries-u_strong) [parent_id](./core.md#lexicon_entries-parent_id) [headword](./core.md#lexicon_entries-headword) [transliteration](./core.md#lexicon_entries-transliteration) [brief_morph_code_id](./core.md#lexicon_entries-brief_morph_code_id)
- [morph_codes](./core.md#morph_codes) — `morph_codes` in `core.sqlite`. Each grammar code once. Slots are stable tokens. Sentences live in ui_morph_text. [id](./core.md#morph_codes-id) [language](./core.md#morph_codes-language) [code](./core.md#morph_codes-code) [function](./core.md#morph_codes-function) [tense_stem](./core.md#morph_codes-tense_stem) [voice](./core.md#morph_codes-voice) [mood_form](./core.md#morph_codes-mood_form) [person](./core.md#morph_codes-person) [number](./core.md#morph_codes-number) [gender](./core.md#morph_codes-gender)
- [proper_nouns](./core.md#proper_nouns) — `proper_nouns` in `core.sqlite`. One person, place, or other named thing (TIPNR). Sentences about them are ui_proper_noun_text. [id](./core.md#proper_nouns-id) [category](./core.md#proper_nouns-category) [unified_name](./core.md#proper_nouns-unified_name) [u_strong](./core.md#proper_nouns-u_strong)
- [proper_noun_names](./core.md#proper_noun_names) — `proper_noun_names` in `core.sqlite`. Every spelling of that person. Simon, Peter, and Cephas are three rows under one proper_noun_id. [id](./core.md#proper_noun_names-id) [proper_noun_id](./core.md#proper_noun_names-proper_noun_id) [significance](./core.md#proper_noun_names-significance) [unique_name](./core.md#proper_noun_names-unique_name) [d_strong](./core.md#proper_noun_names-d_strong) [e_strong](./core.md#proper_noun_names-e_strong) [original_text](./core.md#proper_noun_names-original_text)
- [proper_noun_references](./core.md#proper_noun_references) — `proper_noun_references` in `core.sqlite`. One row each time that spelling occurs in a verse. [id](./core.md#proper_noun_references-id) [proper_noun_name_id](./core.md#proper_noun_references-proper_noun_name_id) [verse_id](./core.md#proper_noun_references-verse_id) [occurrence](./core.md#proper_noun_references-occurrence)
- [proper_noun_relations](./core.md#proper_noun_relations) — `proper_noun_relations` in `core.sqlite`. One family link. This is the family map. [id](./core.md#proper_noun_relations-id) [proper_noun_id](./core.md#proper_noun_relations-proper_noun_id) [related_proper_noun_id](./core.md#proper_noun_relations-related_proper_noun_id) [relation_type](./core.md#proper_noun_relations-relation_type) [qualifier](./core.md#proper_noun_relations-qualifier)
- [versification_mappings](./core.md#versification_mappings) — `versification_mappings` in `core.sqlite`. How another numbering lines up with the standard verse. Footnote sentences are ui_versification_text. No row means the numbers already match. [id](./core.md#versification_mappings-id) [source_type](./core.md#versification_mappings-source_type) [source_verse_id](./core.md#versification_mappings-source_verse_id) [standard_verse_id](./core.md#versification_mappings-standard_verse_id) [action](./core.md#versification_mappings-action) [note_class](./core.md#versification_mappings-note_class) [note_marker](./core.md#versification_mappings-note_marker) [tests](./core.md#versification_mappings-tests)
- [tr_meta](./tr-{code}.md#tr_meta) — `meta` (node `tr_meta`) in `tr-{code}.sqlite`. The one description row for this Bible edition. Adding an edition is adding a file. [code](./tr-{code}.md#tr_meta-code) [language](./tr-{code}.md#tr_meta-language) [name](./tr-{code}.md#tr_meta-name) [method_scale](./tr-{code}.md#tr_meta-method_scale) [short_description](./tr-{code}.md#tr_meta-short_description) [versification_tradition](./tr-{code}.md#tr_meta-versification_tradition) [license_note](./tr-{code}.md#tr_meta-license_note)
- [tr_verses](./tr-{code}.md#tr_verses) — `verses` (node `tr_verses`) in `tr-{code}.sqlite`. This edition's sentence for one standard verse. A missing row means this edition has no text there. [verse_id](./tr-{code}.md#tr_verses-verse_id) [text](./tr-{code}.md#tr_verses-text)
- [ui_meta](./ui-{iso}.md#ui_meta) — `meta` (node `ui_meta`) in `ui-{iso}.sqlite`. Which interface language this file is. One row. [language](./ui-{iso}.md#ui_meta-language)
- [ui_book_names](./ui-{iso}.md#ui_book_names) — `book_names` (node `ui_book_names`) in `ui-{iso}.sqlite`. Book title and short label in this language. A missing row falls back to ui-en, then to books.abbreviation. [book_id](./ui-{iso}.md#ui_book_names-book_id) [name](./ui-{iso}.md#ui_book_names-name) [abbreviation](./ui-{iso}.md#ui_book_names-abbreviation)
- [ui_word_glosses](./ui-{iso}.md#ui_word_glosses) — `word_glosses` (node `ui_word_glosses`) in `ui-{iso}.sqlite`. Interlinear gloss for one original word, in this language. Not a copy of the Bible edition. [word_id](./ui-{iso}.md#ui_word_glosses-word_id) [gloss](./ui-{iso}.md#ui_word_glosses-gloss)
- [ui_lexicon_text](./ui-{iso}.md#ui_lexicon_text) — `lexicon_text` (node `ui_lexicon_text`) in `ui-{iso}.sqlite`. Dictionary gloss and article in this language. ui-en holds Abbott-Smith and abridged BDB. [lexicon_entry_id](./ui-{iso}.md#ui_lexicon_text-lexicon_entry_id) [gloss](./ui-{iso}.md#ui_lexicon_text-gloss) [definition_html](./ui-{iso}.md#ui_lexicon_text-definition_html)
- [ui_morph_text](./ui-{iso}.md#ui_morph_text) — `morph_text` (node `ui_morph_text`) in `ui-{iso}.sqlite`. Grammar sentences in this language. The code and the slots stay in morph_codes. [morph_code_id](./ui-{iso}.md#ui_morph_text-morph_code_id) [plain_label](./ui-{iso}.md#ui_morph_text-plain_label) [plain_gloss](./ui-{iso}.md#ui_morph_text-plain_gloss)
- [ui_proper_noun_text](./ui-{iso}.md#ui_proper_noun_text) — `proper_noun_text` (node `ui_proper_noun_text`) in `ui-{iso}.sqlite`. Biography in this language. English tiers from TIPNR land in ui-en. article is that long writeup, not an app article table. [proper_noun_id](./ui-{iso}.md#ui_proper_noun_text-proper_noun_id) [description](./ui-{iso}.md#ui_proper_noun_text-description) [tribe_nation](./ui-{iso}.md#ui_proper_noun_text-tribe_nation) [summary_html](./ui-{iso}.md#ui_proper_noun_text-summary_html) [type_label](./ui-{iso}.md#ui_proper_noun_text-type_label) [briefest](./ui-{iso}.md#ui_proper_noun_text-briefest) [brief](./ui-{iso}.md#ui_proper_noun_text-brief) [short](./ui-{iso}.md#ui_proper_noun_text-short) [article](./ui-{iso}.md#ui_proper_noun_text-article)
- [ui_name_text](./ui-{iso}.md#ui_name_text) — `name_text` (node `ui_name_text`) in `ui-{iso}.sqlite`. The name as readers of this language know it, for one spelling. [proper_noun_name_id](./ui-{iso}.md#ui_name_text-proper_noun_name_id) [translated_name](./ui-{iso}.md#ui_name_text-translated_name)
- [ui_versification_text](./ui-{iso}.md#ui_versification_text) — `versification_text` (node `ui_versification_text`) in `ui-{iso}.sqlite`. Footnote text for one numbering rule. Numbers stay the same. The words follow this language. [mapping_id](./ui-{iso}.md#ui_versification_text-mapping_id) [reversification_note](./ui-{iso}.md#ui_versification_text-reversification_note) [versification_note](./ui-{iso}.md#ui_versification_text-versification_note) [ancient_versions](./ui-{iso}.md#ui_versification_text-ancient_versions)

---

## Indexes

| Where | Index | Why |
| --- | --- | --- |
| verses | `(book_id, chapter, verse, subverse)` unique | open a chapter, shortcuts |
| original_words | `(verse_id, word_index)` unique | interlinear |
| original_word_morphemes | `(word_id, morpheme_index)` unique | popover |
| original_word_morphemes | `(lexicon_entry_id)` | meaning search |
| lexicon_entries | `(d_strong)` unique, `(e_strong)`, `(u_strong)` | lexicon and names |
| morph_codes | `(language, code)` unique | import |
| proper_noun_names | `(d_strong)` | tap a name |
| proper_noun_references | `(proper_noun_name_id, verse_id, occurrence)` unique | verse lists |
| proper_noun_relations | `(proper_noun_id, relation_type)`, `(related_proper_noun_id)` | family map both ways |
| versification_mappings | `(source_type, standard_verse_id)` | comparison |
| tr_verses | FTS5 on `text` | search this edition |
| ui_lexicon_text | FTS5 on `gloss`, plain `definition_html` | meaning search in this language |


## Book ID

| ID | Abbreviation | Name | section | original_corpus |
| --- | --- | --- | --- | --- |
| 1 | Gen | Genesis | 0 | 0 |
| 2 | Exo | Exodus | 0 | 0 |
| 3 | Lev | Leviticus | 0 | 0 |
| 4 | Num | Numbers | 0 | 0 |
| 5 | Deu | Deuteronomy | 0 | 0 |
| 6 | Jos | Joshua | 0 | 0 |
| 7 | Jdg | Judges | 0 | 0 |
| 8 | Rut | Ruth | 0 | 0 |
| 9 | 1Sa | 1 Samuel | 0 | 0 |
| 10 | 2Sa | 2 Samuel | 0 | 0 |
| 11 | 1Ki | 1 Kings | 0 | 0 |
| 12 | 2Ki | 2 Kings | 0 | 0 |
| 13 | 1Ch | 1 Chronicles | 0 | 0 |
| 14 | 2Ch | 2 Chronicles | 0 | 0 |
| 15 | Ezr | Ezra | 0 | 0 |
| 16 | Neh | Nehemiah | 0 | 0 |
| 17 | Est | Esther | 0 | 0 |
| 18 | Job | Job | 0 | 0 |
| 19 | Psa | Psalms | 0 | 0 |
| 20 | Pro | Proverbs | 0 | 0 |
| 21 | Ecc | Ecclesiastes | 0 | 0 |
| 22 | Sng | Song of Songs | 0 | 0 |
| 23 | Isa | Isaiah | 0 | 0 |
| 24 | Jer | Jeremiah | 0 | 0 |
| 25 | Lam | Lamentations | 0 | 0 |
| 26 | Ezk | Ezekiel | 0 | 0 |
| 27 | Dan | Daniel | 0 | 0 |
| 28 | Hos | Hosea | 0 | 0 |
| 29 | Jol | Joel | 0 | 0 |
| 30 | Amo | Amos | 0 | 0 |
| 31 | Oba | Obadiah | 0 | 0 |
| 32 | Jon | Jonah | 0 | 0 |
| 33 | Mic | Micah | 0 | 0 |
| 34 | Nam | Nahum | 0 | 0 |
| 35 | Hab | Habakkuk | 0 | 0 |
| 36 | Zep | Zephaniah | 0 | 0 |
| 37 | Hag | Haggai | 0 | 0 |
| 38 | Zec | Zechariah | 0 | 0 |
| 39 | Mal | Malachi | 0 | 0 |
| 40 | Tob | Tobit | 1 | 2 |
| 41 | Jdt | Judith | 1 | 2 |
| 42 | EsG | Esther (Greek) | 1 | 2 |
| 43 | Wis | Wisdom of Solomon | 1 | 2 |
| 44 | Sir | Sirach | 1 | 2 |
| 45 | Bar | Baruch | 1 | 2 |
| 46 | LJe | Letter of Jeremiah | 1 | 2 |
| 47 | S3Y | Song of the Three | 1 | 2 |
| 48 | Sus | Susanna | 1 | 2 |
| 49 | Bel | Bel and the Dragon | 1 | 2 |
| 50 | 1Ma | 1 Maccabees | 1 | 2 |
| 51 | 2Ma | 2 Maccabees | 1 | 2 |
| 52 | 3Ma | 3 Maccabees | 1 | 2 |
| 53 | 4Ma | 4 Maccabees | 1 | 2 |
| 54 | 1Es | 1 Esdras | 1 | 2 |
| 55 | 2Es | 2 Esdras | 1 | 2 |
| 56 | Man | Prayer of Manasseh | 1 | 2 |
| 57 | Ps2 | Psalm 151 | 1 | 2 |
| 58 | Oda | Odes | 1 | 2 |
| 59 | PsS | Psalms of Solomon | 1 | 2 |
| 60 | JsA | Joshua (alternate) | 2 | 2 |
| 61 | JdB | Judges (alternate) | 2 | 2 |
| 62 | TbS | Tobit (Sinaiticus) | 2 | 2 |
| 63 | SsT | Susanna (Theodotion) | 2 | 2 |
| 64 | DnT | Daniel (Theodotion) | 2 | 2 |
| 65 | BlT | Bel (Theodotion) | 2 | 2 |
| 66 | Mat | Matthew | 3 | 1 |
| 67 | Mrk | Mark | 3 | 1 |
| 68 | Luk | Luke | 3 | 1 |
| 69 | Jhn | John | 3 | 1 |
| 70 | Act | Acts | 3 | 1 |
| 71 | Rom | Romans | 3 | 1 |
| 72 | 1Co | 1 Corinthians | 3 | 1 |
| 73 | 2Co | 2 Corinthians | 3 | 1 |
| 74 | Gal | Galatians | 3 | 1 |
| 75 | Eph | Ephesians | 3 | 1 |
| 76 | Php | Philippians | 3 | 1 |
| 77 | Col | Colossians | 3 | 1 |
| 78 | 1Th | 1 Thessalonians | 3 | 1 |
| 79 | 2Th | 2 Thessalonians | 3 | 1 |
| 80 | 1Ti | 1 Timothy | 3 | 1 |
| 81 | 2Ti | 2 Timothy | 3 | 1 |
| 82 | Tit | Titus | 3 | 1 |
| 83 | Phm | Philemon | 3 | 1 |
| 84 | Heb | Hebrews | 3 | 1 |
| 85 | Jas | James | 3 | 1 |
| 86 | 1Pe | 1 Peter | 3 | 1 |
| 87 | 2Pe | 2 Peter | 3 | 1 |
| 88 | 1Jn | 1 John | 3 | 1 |
| 89 | 2Jn | 2 John | 3 | 1 |
| 90 | 3Jn | 3 John | 3 | 1 |
| 91 | Jud | Jude | 3 | 1 |
| 92 | Rev | Revelation | 3 | 1 |