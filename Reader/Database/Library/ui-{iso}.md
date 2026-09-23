## `ui-{iso}.sqlite`

### ui_meta

SQLite table `meta`. Which interface language this file is. One row.


| Attribute  | Description         | Technical                                                             | Example | Use                                                          |
| ---------- | ------------------- | --------------------------------------------------------------------- | ------- | ------------------------------------------------------------ |
| `language` | Interface language. | TEXT PRIMARY KEY. ISO 639-1. Matches the filename: en ↔ ui-en.sqlite. | en      | Confirm the attached file is the language the reader picked. |


### ui_book_names

SQLite table `book_names`. Book title and short label in this language. A missing row falls back to ui-en, then to books.abbreviation.


| Attribute      | Description                                                                  | Technical                       | Example | Use                                           |
| -------------- | ---------------------------------------------------------------------------- | ------------------------------- | ------- | --------------------------------------------- |
| `book_id`      | Shelf number.                                                                | INTEGER PRIMARY KEY → books.id. |         | Localized picker.                             |
| `name`         | The book's name in this language.                                            | TEXT NOT NULL.                  |         | Picker and headers.                           |
| `abbreviation` | Short label in this language. Shortcuts accept this plus books.abbreviation. | TEXT NOT NULL.                  |         | Localized references and the shortcut parser. |




### ui_word_glosses

SQLite table `word_glosses`. Interlinear gloss for one original word, in this language. Not a copy of the Bible edition.


| Attribute | Description                               | Technical                                                                                                                                    | Example | Use                     |
| --------- | ----------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------- | ------- | ----------------------- |
| `word_id` | Which original token.                     | INTEGER PRIMARY KEY → original_words.id.                                                                                                     |         | Gloss under that token. |
| `gloss`   | Short meaning of this word in this verse. | TEXT NOT NULL. English comes from TAGNT/TAHOT. Another language is a translation of those glosses. Conjoined tokens read the anchor's gloss. |         | Interlinear line.       |




### ui_lexicon_text

SQLite table `lexicon_text`. Dictionary gloss and article in this language. ui-en holds Abbott-Smith and abridged BDB.


| Attribute          | Description                                         | Technical                                                                     | Example | Use                              |
| ------------------ | --------------------------------------------------- | ----------------------------------------------------------------------------- | ------- | -------------------------------- |
| `lexicon_entry_id` | Which dictionary sense.                             | INTEGER PRIMARY KEY → lexicon_entries.id.                                     |         | Popover body and meaning search. |
| `gloss`            | One-word default meaning, outside any single verse. | TEXT NOT NULL. FTS column.                                                    |         | Lexicon list and meaning search. |
| `definition_html`  | The longer dictionary article.                      | TEXT NOT NULL. HTML. ref tags become verse chips. FTS uses a plain-text copy. |         | Lexicon section of word details. |




### ui_morph_text

SQLite table `morph_text`. Grammar sentences in this language. The code and the slots stay in morph_codes.


| Attribute       | Description                                       | Technical                             | Example | Use                        |
| --------------- | ------------------------------------------------- | ------------------------------------- | ------- | -------------------------- |
| `morph_code_id` | Which grammar code.                               | INTEGER PRIMARY KEY → morph_codes.id. |         | Popover grammar sentences. |
| `plain_label`   | The parse written in grammar words.               | TEXT NOT NULL.                        |         | Advanced grammar toggle.   |
| `plain_gloss`   | One everyday sentence for what the grammar means. | TEXT NOT NULL.                        |         | Default grammar line.      |




### ui_proper_noun_text

SQLite table `proper_noun_text`. Biography in this language. English tiers from TIPNR land in ui-en. article is that long writeup, not an app article table.


| Attribute        | Description                                                                                            | Technical                                            | Example                               | Use                                                                                                    |
| ---------------- | ------------------------------------------------------------------------------------------------------ | ---------------------------------------------------- | ------------------------------------- | ------------------------------------------------------------------------------------------------------ |
| `proper_noun_id` | Who.                                                                                                   | INTEGER PRIMARY KEY → proper_nouns.id.               |                                       | Name screen.                                                                                           |
| `description`    | One line: role and era.                                                                                | TEXT NOT NULL.                                       |                                       | Line under the name.                                                                                   |
| `tribe_nation`   | People-group of the father, when TIPNR has one.                                                        | TEXT NOT NULL. Empty if none.                        |                                       | Fact line.                                                                                             |
| `summary_html`   | One paragraph.                                                                                         | TEXT NOT NULL. HTML br and ref, as in TIPNR.         |                                       | Medium writeup.                                                                                        |
| `type_label`     | Man, woman, or kind of place, in this language.                                                        | TEXT NOT NULL. Core category stays the coarse token. |                                       | Subtitle chip.                                                                                         |
| `briefest`       | 1 to 3 words                                                                                           | TEXT NOT NULL.                                       | *"Father of a multitude"* for Abraham | Popover chip.                                                                                          |
| `brief`          | 1 short sentence.                                                                                      | TEXT NOT NULL.                                       | 1 short sentence.                     | small sub-caption or parenthesis next to the title text.                                               |
| `short`          | 1–2 paragraphs summarizing their absolute historical highlight.                                        | TEXT NOT NULL.                                       |                                       | In the **inline popup sheet** that triggers the moment a user taps a proper noun inside a Bible verse. |
| `article`        | Multi-paragraph detailed breakdown including full context, family linkages, and theological relevance. | TEXT NOT NULL.                                       |                                       | The destination page when a user clicks *"Read Full Article"* inside the popup sheet                   |




### ui_name_text

SQLite table `name_text`. The name as readers of this language know it, for one spelling.


| Attribute             | Description                                                                 | Technical                                   | Example | Use                         |
| --------------------- | --------------------------------------------------------------------------- | ------------------------------------------- | ------- | --------------------------- |
| `proper_noun_name_id` | Which spelling.                                                             | INTEGER PRIMARY KEY → proper_noun_names.id. |         | Label for that spelling.    |
| `translated_name`     | The familiar name in this language. ui-en is the ESV-style name from TIPNR. | TEXT NOT NULL.                              |         | Name lists and also-called. |




### ui_versification_text

SQLite table `versification_text`. Footnote text for one numbering rule. Numbers stay the same. The words follow this language.


| Attribute              | Description                                        | Technical                                                                               | Example | Use                                               |
| ---------------------- | -------------------------------------------------- | --------------------------------------------------------------------------------------- | ------- | ------------------------------------------------- |
| `mapping_id`           | Which alignment rule.                              | INTEGER PRIMARY KEY → versification_mappings.id.                                        |         | Footnote body.                                    |
| `reversification_note` | Footnote template. %...% is a slot the app fills.  | TEXT NOT NULL. Empty if the source has no template.                                     |         | Footnote when the reader asks why numbers differ. |
| `versification_note`   | Short note next to the verse number.               | TEXT NOT NULL. Empty if none.                                                           |         | Superscript badge text.                           |
| `ancient_versions`     | One line listing Hebrew, Latin, and Greek numbers. | TEXT NOT NULL. Empty if TVTMS has no ancient-version cell. Labels are in this language. |         | Study footnote.                                   |


