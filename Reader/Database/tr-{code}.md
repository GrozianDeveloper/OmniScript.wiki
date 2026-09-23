## `tr-{code}.sqlite`

### tr_meta

SQLite table `meta`. The one description row for this Bible edition. Adding an edition is adding a file.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="tr_meta-code"></a>`code` | Short id of this edition. | TEXT PRIMARY KEY. Matches the filename: KJV ↔ tr-kjv.sqlite. | KJV | Picker id. Setting for which Bible is open. |
| <a id="tr_meta-language"></a>`language` | Language of the verse sentences. Can differ from the interface language. | TEXT NOT NULL. ISO 639-1. | en | Font, hyphenation, and search language. |
| <a id="tr_meta-name"></a>`name` | Full name on the picker, in the edition's own language. | TEXT NOT NULL. Stored here so a new edition does not rewrite core. | | Picker title. |
| <a id="tr_meta-method_scale"></a>`method_scale` | Dot on a line from word-for-word to thought-for-thought. | INTEGER NOT NULL, 0 through 100. Chosen when the edition is packed, not computed from STEP. VoiceOver bands: 0–33, 34–66, 67–100. | | Picker indicator. |
| <a id="tr_meta-short_description"></a>`short_description` | One line under the name. | TEXT NOT NULL. | | Picker subtitle. |
| <a id="tr_meta-versification_tradition"></a>`versification_tradition` | Which verse-number tradition this edition follows. | TEXT NOT NULL. Equals versification_mappings.source_type, or standard when numbers already match KJV/NRSV. | standard | Comparison, step 2. |
| <a id="tr_meta-license_note"></a>`license_note` | Rights line for this text. | TEXT NOT NULL. Empty when no notice is required beyond the STEP credit. | | Licenses screen, when this file is installed. |

### tr_verses

SQLite table `verses`. This edition's sentence for one standard verse. A missing row means this edition has no text there.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="tr_verses-verse_id"></a>`verse_id` | The same verse number core uses. | INTEGER PRIMARY KEY → verses.id. | | Chapter text, search results, comparison. |
| <a id="tr_verses-text"></a>`text` | The verse sentence plus compact markup from the [original file](../../Library/Database/translation.md). Strong tags are stored [`d_strong`](./core.md#lexicon_entries-d_strong) (`G1G`, `H2148v`, `G20001`). Not zero-padded. | TEXT NOT NULL. FTS5 `verses_fts` indexes the sentence with markup removed. | | Reading screen and in-edition search. |
