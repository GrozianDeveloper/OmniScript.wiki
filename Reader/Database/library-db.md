# Library

## Storage-efficiency rules used throughout

1. **No raw dStrong/morph-code strings repeated per row.** `"G0976=N-NSF"` appears ~140,000 times across TAGNT/TAHOT — it's normalized once into `lexicon_entries` / `morph_codes` and referenced by `INTEGER` FK. This is the single biggest size win (turns megabytes of repeated text into two small lookup tables + integer joins).
2. **Bitmask instead of join table for editions.** TAGNT's 8 editions (NA28, NA27, Tyn, SBL, WH, Treg, TR, Byz) become one `INTEGER` bitmask column on `original_words` instead of a `word_editions` join table — 1 byte vs. up to 8 join rows per word.
3. `INTEGER PRIMARY KEY` everywhere (SQLite `rowid` alias) — 8-byte keys, fastest joins, no separate index needed for the PK itself.
4. `WITHOUT ROWID` on small, natural-key lookup tables (`books`, `morph_codes`, `translations`) — they're read constantly and never grow, so a clustered index beats a rowid indirection.
5. **Canonical verse table shared by every translation.** `book/chapter/verse/subverse` strings are stored exactly once in `verses`; every translation, every original-language word, every cross-reference points at `verse_id`, never at a string reference.
6. **FTS5 only where free text is actually searched** (`translation_verses.text`, `lexicon_entries.gloss`+`definition`) — not on structured columns, which stay in normal B-tree indexes.
7. Content DB opened `PRAGMA query_only = ON` at launch — guarantees no accidental write ever touches the shipped file (and lets SQLite skip journal overhead for it).

---

## Full schema

Every column from the table reference below; user-data `highlights` from [Readme](./Readme.md).

```mermaid
erDiagram
    BOOKS ||--o{ VERSES : contains
    VERSES ||--o{ TRANSLATION_VERSES : "rendered as"
    TRANSLATIONS ||--o{ TRANSLATION_VERSES : renders
    VERSES ||--o{ ORIGINAL_WORDS : contains
    ORIGINAL_WORDS ||--o{ ORIGINAL_WORD_MORPHEMES : "splits into"
    ORIGINAL_WORD_MORPHEMES }o--|| LEXICON_ENTRIES : tags
    ORIGINAL_WORD_MORPHEMES }o--|| MORPH_CODES : parses
    LEXICON_ENTRIES }o--o| MORPH_CODES : "brief grammar"
    LEXICON_ENTRIES ||--o{ LEXICON_ENTRIES : "parent sense"
    VERSES ||--o{ VERSIFICATION_MAPPINGS : "source ref"
    VERSES ||--o{ VERSIFICATION_MAPPINGS : "standard ref"
    PROPER_NOUNS ||--o{ PROPER_NOUN_NAMES : "spelled as"
    PROPER_NOUN_NAMES ||--o{ PROPER_NOUN_REFERENCES : "occurs at"
    PROPER_NOUN_REFERENCES }o--|| VERSES : points_to
    PROPER_NOUNS ||--o{ PROPER_NOUN_RELATIONS : "related to"
    PROPER_NOUNS ||--o{ LEXICON_ENTRIES : "may reuse"
    VERSES ||--o{ HIGHLIGHTS : highlighted
    TRANSLATIONS ||--o{ HIGHLIGHTS : highlights

    BOOKS {
        TEXT osis_code PK "WITHOUT ROWID; Gen, Mat, Jhn"
        INTEGER testament "0=OT 1=NT"
        INTEGER canon_order
        INTEGER chapter_count
    }
    VERSES {
        INTEGER id PK
        TEXT book FK
        INTEGER chapter
        INTEGER verse
        INTEGER subverse "NULL; a/b suffix"
    }
    TRANSLATIONS {
        INTEGER id PK
        TEXT code "KJV, RST, ORIG_HEB, ORIG_GRK"
        TEXT language "ISO"
        INTEGER method_scale "0 word-to-word to 100 thought-to-thought"
        TEXT short_description
    }
    TRANSLATION_VERSES {
        INTEGER translation_id PK, FK
        INTEGER verse_id PK, FK
        TEXT text
    }
    ORIGINAL_WORDS {
        INTEGER id PK
        INTEGER verse_id FK
        INTEGER word_index
        INTEGER testament "0=Heb 1=Grk"
        TEXT surface_text
        TEXT transliteration
        TEXT gloss
        TEXT gloss_es "NULL; TAGNT only"
        INTEGER editions_bitmask "NA28 NA27 Tyn SBL WH Treg TR Byz"
        INTEGER added_for_readability "boolean"
    }
    ORIGINAL_WORD_MORPHEMES {
        INTEGER id PK
        INTEGER word_id FK
        INTEGER morpheme_index
        INTEGER lexicon_entry_id FK
        INTEGER morph_code_id FK
    }
    LEXICON_ENTRIES {
        INTEGER id PK
        INTEGER language "0=Heb 1=Grk"
        TEXT e_strong
        TEXT d_strong
        TEXT u_strong
        INTEGER parent_d_strong_id FK "NULL; multi-sense parent"
        TEXT headword
        TEXT transliteration
        INTEGER brief_morph_code_id FK
        TEXT gloss
        TEXT definition_html
    }
    MORPH_CODES {
        INTEGER id PK "WITHOUT ROWID"
        INTEGER language "0=Heb 1=Grk"
        TEXT code "e.g. V-AAI-3S"
        TEXT function
        TEXT tense_stem
        TEXT voice
        TEXT mood_form
        TEXT person
        TEXT number
        TEXT gender "NULL; Hebrew only"
        TEXT plain_label
        TEXT plain_gloss
    }
    PROPER_NOUNS {
        INTEGER id PK
        TEXT category "person/place/place_person/other"
        TEXT unified_name
        TEXT u_strong
        TEXT description
        TEXT tribe_nation
        TEXT summary_html
        TEXT type
        TEXT briefest
        TEXT brief
        TEXT short
        TEXT article
    }
    PROPER_NOUN_NAMES {
        INTEGER id PK
        INTEGER proper_noun_id FK
        TEXT significance "named/group"
        TEXT unique_name
        TEXT d_strong
        TEXT e_strong
        TEXT original_text
        TEXT translated_name
    }
    PROPER_NOUN_REFERENCES {
        INTEGER id PK
        INTEGER proper_noun_name_id FK
        INTEGER verse_id FK
        TEXT occurrence_suffix "a/b in-verse"
    }
    PROPER_NOUN_RELATIONS {
        INTEGER id PK
        INTEGER proper_noun_id FK
        INTEGER related_proper_noun_id FK
        TEXT relation_type "parent_male/female sibling partner offspring"
        TEXT qualifier "NULL; descended/ancestor/founder"
    }
    VERSIFICATION_MAPPINGS {
        INTEGER id PK
        TEXT source_type
        INTEGER source_verse_id FK
        INTEGER standard_verse_id FK
        TEXT action "keep/renumber/merge/concatenation"
        TEXT note_marker
        TEXT reversification_note
        TEXT versification_note
        TEXT ancient_versions
        TEXT tests "NULL; conditional rules"
    }
    HIGHLIGHTS {
        INTEGER id PK
        INTEGER verse_id FK
        INTEGER translation_id FK
        INTEGER start_word_index
        INTEGER end_word_index
        TEXT color
        INTEGER created_at
    }
```

## Original-language & lexical core

```mermaid
erDiagram
    BOOKS ||--o{ VERSES : contains
    VERSES ||--o{ TRANSLATION_VERSES : "rendered as"
    TRANSLATIONS ||--o{ TRANSLATION_VERSES : renders
    VERSES ||--o{ ORIGINAL_WORDS : contains
    ORIGINAL_WORDS ||--o{ ORIGINAL_WORD_MORPHEMES : "splits into"
    ORIGINAL_WORD_MORPHEMES }o--|| LEXICON_ENTRIES : tags
    ORIGINAL_WORD_MORPHEMES }o--|| MORPH_CODES : parses
    LEXICON_ENTRIES }o--o| MORPH_CODES : "brief grammar"
    VERSES ||--o{ VERSIFICATION_MAPPINGS : "source ref"
    VERSES ||--o{ VERSIFICATION_MAPPINGS : "standard ref"
    PROPER_NOUNS ||--o{ PROPER_NOUN_NAMES : "spelled as"
    PROPER_NOUN_NAMES ||--o{ PROPER_NOUN_REFERENCES : "occurs at"
    PROPER_NOUN_REFERENCES }o--|| VERSES : points_to
    PROPER_NOUNS ||--o{ PROPER_NOUN_RELATIONS : "related to"
    PROPER_NOUNS ||--o{ LEXICON_ENTRIES : "may reuse"
```


---

## Table reference

### `books`

*(WITHOUT ROWID, keyed on* `osis_code`*)* — one row per Bible book, canonical UBS 3-letter codes from the STEPBible reference-abbreviation list (`STEP-datasets.md` → Data format notes).


| Column          | Type    | Notes                                                                               |
| --------------- | ------- | ----------------------------------------------------------------------------------- |
| `osis_code`     | TEXT PK | `Gen`, `Mat`, `Jhn` … (the exact STEP abbreviation, so refs never need translation) |
| `testament`     | INTEGER | 0 = OT, 1 = NT                                                                      |
| `canon_order`   | INTEGER | Display order                                                                       |
| `chapter_count` | INTEGER | For UI pagination without a COUNT query                                             |


**Used by:** every reading screen, Bible Shortcuts parser, chapter/book pickers.

---

### `verses`

The canonical anchor. One row per **Standard (English/KJV-NRSV) versification** verse — this is deliberately the `StandardRef` space from TVTMS (`STEP-datasets.md §6`), so every other table joins here and versification differences are resolved once, not per-translation.


| Column     | Type            | Notes                                                        |
| ---------- | --------------- | ------------------------------------------------------------ |
| `id`       | INTEGER PK      |                                                              |
| `book`     | TEXT FK → books |                                                              |
| `chapter`  | INTEGER         |                                                              |
| `verse`    | INTEGER         |                                                              |
| `subverse` | INTEGER NULL    | e.g. the `!a`/`!b` suffix in TVTMS `SourceRef`/`StandardRef` |


Indexed on `(book, chapter, verse, subverse)` — the lookup path for every deep link and Bible Shortcut.

**Used by:** Bible Shortcuts, all translations, original-language text, proper-noun references, versification, highlights, family-tree filter-by-book/chapter.

---

### `translations`

One row per Bible edition available in-app, **including the two original-language "translations"** (interlinear Hebrew, interlinear Greek) so the UI treats them uniformly. From `STEP-datasets.md §1, §2, §8`.


| Column              | Type       | Notes                                                                                                 |
| ------------------- | ---------- | ----------------------------------------------------------------------------------------------------- |
| `id`                | INTEGER PK |                                                                                                       |
| `code`              | TEXT       | `KJV`, `RST`, `ORIG_HEB`, `ORIG_GRK`                                                                  |
| `language`          | TEXT       | ISO code                                                                                              |
| `method_scale`      | INTEGER    | 0 (fully word-to-word) … 100 (fully thought-to-thought) — drives the **Translation Selection slider** |
| `short_description` | TEXT       | One-liner shown under the translation name in the picker                                              |


---

### `translation_verses`


| Column           | Type       | Notes               |
| ---------------- | ---------- | ------------------- |
| `translation_id` | INTEGER FK |                     |
| `verse_id`       | INTEGER FK |                     |
| `text`           | TEXT       | Rendered verse text |


PK `(translation_id, verse_id)`. **FTS5 shadow table** `translation_verses_fts` (content-linked, not duplicated) covers keyword search across all installed translations at once.

---

### `original_words`

One row per Greek/Hebrew token, from TAGNT/TAHOT (`STEP-datasets.md §1, §2`).


| Column                  | Type       | Notes                                                                                                                        |
| ----------------------- | ---------- | ---------------------------------------------------------------------------------------------------------------------------- |
| `id`                    | INTEGER PK |                                                                                                                              |
| `verse_id`              | INTEGER FK |                                                                                                                              |
| `word_index`            | INTEGER    | Order within verse                                                                                                           |
| `testament`             | INTEGER    | 0=Heb, 1=Grk                                                                                                                 |
| `surface_text`          | TEXT       | Pointed/accented original text                                                                                               |
| `transliteration`       | TEXT       |                                                                                                                              |
| `gloss`                 | TEXT       | Context-sensitive English gloss (TAGNT/TAHOT col 3/4)                                                                        |
| `gloss_es`              | TEXT NULL  | Spanish gloss (TAGNT only)                                                                                                   |
| `editions_bitmask`      | INTEGER    | 1 bit per NA28/NA27/Tyn/SBL/WH/Treg/TR/Byz — powers **interlinear/translation-transparency highlighting**                    |
| `added_for_readability` | INTEGER    | boolean — word has no original-language anchor (supplied by translators); powers **"highlight words added for readability"** |


---

### `original_word_morphemes`

Hebrew words split into prefix/root/suffix under one `original_words` row (TAHOT col 5/6, `/`-separated); Greek is normally 1 row here per word. This table is what makes both languages fit the same schema.


| Column             | Type                         | Notes                 |
| ------------------ | ---------------------------- | --------------------- |
| `id`               | INTEGER PK                   |                       |
| `word_id`          | INTEGER FK → original_words  |                       |
| `morpheme_index`   | INTEGER                      | Order within the word |
| `lexicon_entry_id` | INTEGER FK → lexicon_entries |                       |
| `morph_code_id`    | INTEGER FK → morph_codes     |                       |


**Used by:** Word Details popover, Deep Morphological Breakdown, "in-the-beginning" prefix splitting.

---

### `lexicon_entries`

From TBESG/TBESH (`STEP-datasets.md §3, §4`). Replaces flat Strong's with the disambiguated system.


| Column                | Type                     | Notes                                                                                    |
| --------------------- | ------------------------ | ---------------------------------------------------------------------------------------- |
| `id`                  | INTEGER PK               |                                                                                          |
| `language`            | INTEGER                  | 0=Heb, 1=Grk                                                                             |
| `e_strong`            | TEXT                     | Extended Strong's, e.g. `G0026`                                                          |
| `d_strong`            | TEXT                     | Disambiguated, e.g. `G2264H`                                                             |
| `u_strong`            | TEXT                     | Unified                                                                                  |
| `parent_d_strong_id`  | INTEGER NULL FK → self   | Set when this row is "a Meaning of" another (multi-sense entries, `STEP-datasets.md §3`) |
| `headword`            | TEXT                     |                                                                                          |
| `transliteration`     | TEXT                     |                                                                                          |
| `brief_morph_code_id` | INTEGER FK → morph_codes | The `G:N-F`-style brief code                                                             |
| `gloss`               | TEXT                     | One-word default                                                                         |
| `definition_html`     | TEXT                     | Full brief-lexicon article (Abbott-Smith / Abridged BDB)                                 |


`e_strong`, `d_strong` indexed (unique-ish; multiple rows share `e_strong` when disambiguated). **FTS5** on `gloss` + a stripped-HTML copy of `definition_html` → **Sophisticated Semantic Search**: search "agape love" → match `lexicon_entries` → join `original_word_morphemes` → join `verses`, independent of which English/Russian word each translation used.

---

### `morph_codes`

From TEGMC/TEHMC (`STEP-datasets.md §7`). Every code stored exactly once; three display layers pre-split into columns so the UI never parses the `;`-joined string at runtime.


| Column        | Type                       | Notes                                                  |
| ------------- | -------------------------- | ------------------------------------------------------ |
| `id`          | INTEGER PK (WITHOUT ROWID) |                                                        |
| `language`    | INTEGER                    | 0=Heb, 1=Grk                                           |
| `code`        | TEXT                       | Raw code, e.g. `V-AAI-3S`                              |
| `function`    | TEXT                       | `Verb`                                                 |
| `tense_stem`  | TEXT                       | `Aorist` / `Qal`                                       |
| `voice`       | TEXT                       |                                                        |
| `mood_form`   | TEXT                       |                                                        |
| `person`      | TEXT                       |                                                        |
| `number`      | TEXT                       |                                                        |
| `gender`      | TEXT NULL                  | Hebrew only                                            |
| `plain_label` | TEXT                       | `"Verb Aorist Active Indicative 3rd Singular"`         |
| `plain_gloss` | TEXT                       | `"an ACTION that happened…"` — the lay-reader sentence |


**Used by:** Deep Morphological Breakdown, with a Simple/Advanced toggle switching between `plain_gloss` and `plain_label`/raw `code`.

---

### `proper_nouns`, `proper_noun_names`, `proper_noun_references`, `proper_noun_relations`

From TIPNR (`STEP-datasets.md §5`).

`proper_nouns` — one row per individual/place/thing:
`id, category(person/place/place_person/other), unified_name, u_strong, description, tribe_nation, summary_html, type, briefest, brief, short, article`

`proper_noun_names` — every spelling/name-form:
`id, proper_noun_id, significance(named/group), unique_name, d_strong, e_strong, original_text, translated_name`

`proper_noun_references` — every verse occurrence:
`id, proper_noun_name_id, verse_id, occurrence_suffix` (the `a`/`b` disambiguator for multiple hits in one verse)

`proper_noun_relations` — self-referencing, this *is* the Family Tree Map data:
`id, proper_noun_id, related_proper_noun_id, relation_type(parent_male/parent_female/sibling/partner/offspring), qualifier(descended/ancestor/founder/null)`

Indexed on `(proper_noun_id, relation_type)` and `(related_proper_noun_id)` for **both-direction traversal** (a graph query needs to walk up to parents and down to offspring equally fast).

**Used by:** Name Standardization, Word Details "tap Aaron" links, Family Tree Map (full traversal + filter-by-branch via recursive CTE on `proper_noun_relations`, filter-by-book/chapter via join through `proper_noun_references` → `verses`).

---

### `versification_mappings`

From TVTMS (`STEP-datasets.md §6`).


| Column                 | Type                | Notes                                                                                                                                                 |
| ---------------------- | ------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `id`                   | INTEGER PK          |                                                                                                                                                       |
| `source_type`          | TEXT                | Tradition this row's `source_verse_id` follows                                                                                                        |
| `source_verse_id`      | INTEGER FK → verses |                                                                                                                                                       |
| `standard_verse_id`    | INTEGER FK → verses |                                                                                                                                                       |
| `action`               | TEXT                | `keep/renumber/merge/concatenation/…`                                                                                                                 |
| `note_marker`          | TEXT                | Necessary/Optional/Academic + footnote anchor                                                                                                         |
| `reversification_note` | TEXT                | Template string                                                                                                                                       |
| `versification_note`   | TEXT                | Inline alt-numbering note                                                                                                                             |
| `ancient_versions`     | TEXT                | Pre-joined "Hebrew=x • Latin=y • Greek=z" display string                                                                                              |
| `tests`                | TEXT NULL           | Only populated for the small conditional-rule subset — evaluated by a tiny rule engine, not a plain lookup, exactly as noted in `STEP-datasets.md §6` |


**Used by:** Translation Comparison (parallel-column verse alignment), the small "differs from Standard" badge on verse numbers.

---

