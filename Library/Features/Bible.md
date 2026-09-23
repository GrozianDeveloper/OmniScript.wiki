# Bible features

Dataset columns: [STEP datasets](../STEPData/Readme.md). On-device tables: [library databases](../../Reader/Database/library-db.md). Reader checklist: [Bible](../../Reader/Features/Bible.md). Steps: [Feature recipe](../../Reader/Database/Feature-Recipe.md). Edition source file: [translation](../Database/translation.md).

Links below open the matching table.

Hebrew and Greek stay in `core.sqlite`. Each Bible edition is `tr-{code}.sqlite`. Each interface language is `ui-{iso}.sqlite`.

Not in this library: articles, article tags, article blocks, tags, speakers, notes, bookmarks, highlights.

---

## 1. Word details

**Simple:** tap a word, see the original form, a short meaning, grammar, and a dictionary paragraph.

**Data, in order:**

1. [original_words](../../Reader/Database/core.md#original_words) — `verse_id` + `word_index`
2. [original_word_morphemes](../../Reader/Database/core.md#original_word_morphemes) — prefix / root / suffix
3. [lexicon_entries](../../Reader/Database/core.md#lexicon_entries) — headword, Strong ids
4. [morph_codes](../../Reader/Database/core.md#morph_codes) — code and slots
5. [ui_lexicon_text](../../Reader/Database/ui-{iso}.md#ui_lexicon_text) — gloss and article in the interface language
6. [ui_morph_text](../../Reader/Database/ui-{iso}.md#ui_morph_text) — `plain_gloss` by default; advanced uses `plain_label`, then raw `code`

Hebrew often returns two or three chips. Greek is usually one. Each chip can be tapped on its own.

If `lexicon_entries.u_strong` matches `proper_nouns.u_strong`, show a name chip that opens §2. Confirm the person with the current `verse_id` so two people who share a name stay apart.

Popover on iPad and Mac, bottom sheet on iPhone and Android. Three text sizes (title, grammar, article) so Dynamic Type can scale them.

---

## 2. Name standardization

**Simple:** one person, even when the Bible spells the name three ways.

**Data:** [proper_nouns](../../Reader/Database/core.md#proper_nouns), [proper_noun_names](../../Reader/Database/core.md#proper_noun_names), [proper_noun_references](../../Reader/Database/core.md#proper_noun_references). Prose in [ui_proper_noun_text](../../Reader/Database/ui-{iso}.md#ui_proper_noun_text) (`briefest` → `brief` → `short` → `article`) and [ui_name_text](../../Reader/Database/ui-{iso}.md#ui_name_text) `translated_name`.

Open the short chip from §1, then longer sections on demand. "Every verse" is every reference under every spelling of that `proper_noun_id`.

---

## 3. Lexicon browser

**Simple:** look up a word without standing in a verse.

Same [lexicon_entries](../../Reader/Database/core.md#lexicon_entries) plus [ui_lexicon_text](../../Reader/Database/ui-{iso}.md#ui_lexicon_text). Group rows by `e_strong`. Show each `d_strong` as its own row. Screens store `lexicon_entries.id`, not the bare Strong number.

---

## 4. Deep morphology

**Simple:** the advanced state of the grammar block in §1.

Legend reads [morph_codes](../../Reader/Database/core.md#morph_codes) slots (`function`, `tense_stem`, `voice`, `mood_form`, `person`, `number`, `gender`) and shows [ui_morph_text](../../Reader/Database/ui-{iso}.md#ui_morph_text) for the words. Empty slots stay hidden.

---

## 5. Choose a translation

**Simple:** pick a Bible edition without changing the interface language.

**Data:** one row in [tr_meta](../../Reader/Database/tr-{code}.md#tr_meta): `name`, `short_description`, `method_scale` (0 word-for-word … 100 thought-for-thought), `language`.

The picker lists installed `tr-` files. Installing an edition is adding a file. `method_scale` is chosen when the edition is packed, not computed from STEP.

VoiceOver speaks a band (word-for-word / balanced / thought-for-thought), not the dot's position alone.

---

## 6. Search by original meaning

**Simple:** search "love" or "любовь" and find the verses that use that Hebrew or Greek word, whatever the open Bible says.

1. FTS in [ui_lexicon_text](../../Reader/Database/ui-{iso}.md#ui_lexicon_text) (`gloss`, plain definition) for the interface language. If that file has no row, use `ui-en`.
2. Take `lexicon_entry_id`s.
3. [original_word_morphemes](../../Reader/Database/core.md#original_word_morphemes) `lexicon_entry_id` → [original_words](../../Reader/Database/core.md#original_words) → [verses](../../Reader/Database/core.md#verses).
4. Show [tr_verses](../../Reader/Database/tr-{code}.md#tr_verses) `text` for the open edition and mark the original word.

Walk lexicon → morpheme → word. The morpheme index on `lexicon_entry_id` is what keeps this small.

Keyword search inside one edition is different: FTS on that file's `tr_verses.text` only.

---

## 7. Bible shortcuts

**Simple:** `Jhn 3:16` or `1Co 13` opens that verse.

1. Match the book token to [books.abbreviation](../../Reader/Database/core.md#books-abbreviation), or to [ui_book_names.abbreviation](../../Reader/Database/ui-{iso}.md#ui_book_names-abbreviation) when the label is translated.
2. Build `verse_id` = `book_id * 10000000 + chapter * 10000 + verse * 10 + subverse` (`subverse` 0 whole, 1 = a, 2 = b).
3. Open [verses](../../Reader/Database/core.md#verses).

`Jhn` is book 69, so John 3:16 is `690030160`. OT and NT codes are the first three letters, except `Jdg`, `Sng`, `Ezk`, `Jol`, `Nam`, `Mrk`, `Jhn`, `Php`, `Phm`, `Jas`, `1Jn`, `2Jn`, `3Jn`. Apocrypha and alternate manuscripts use their STEP codes (`EsG`, `LJe`, `JsA`).

The address lives here, once. A [translation file](../Database/translation.md) does not repeat book codes or a cite list. Name hits are [proper_noun_references.verse_id](../../Reader/Database/core.md#proper_noun_references-verse_id). Dictionary cites are `ref` in [ui_lexicon_text.definition_html](../../Reader/Database/ui-{iso}.md#ui_lexicon_text).

---

## 8. Several editions

**Simple:** switch edition, or put two editions side by side. Verse ids stay the same.

Attach a second `tr-` file. Same verse-row layout as §9. Interlinear glosses come from [ui_word_glosses](../../Reader/Database/ui-{iso}.md#ui_word_glosses), not from the edition file, so KJV and ESV share one English gloss file.

---

## 9. Verse numbers that differ

**Simple:** Psalm numbers and a few Old Testament verses do not match across editions. Line the columns up by the standard verse, then show the other number.

1. Standard verse id of the row on screen.
2. [tr_meta.versification_tradition](../../Reader/Database/tr-{code}.md#tr_meta-versification_tradition) of the other edition. `standard` means no mapping.
3. [versification_mappings](../../Reader/Database/core.md#versification_mappings) where `standard_verse_id` matches and `source_type` is that tradition.
4. `keep` — same verse. `renumber` — badge from [ui_versification_text.versification_note](../../Reader/Database/ui-{iso}.md#ui_versification_text-versification_note). `merge` or `concatenation` — one column spans several [tr_verses](../../Reader/Database/tr-{code}.md#tr_verses) rows.
5. Evaluate `tests` only when that cell is not empty.

Columns scroll locked to `standard_verse_id`.

How the rows are built and applied: [Versification engine](#versification-engine). Source: [TVTMS](../STEPData/Readme.md#6-tvtms--translators-versification-traditions-with-methodology-for-standardisation).

---

## Versification engine

**Simple:** every edition is stored on the KJV/NRSV verse id. A tradition only changes which number is painted, and which source lines fold into that id.

Source: [TVTMS](../STEPData/Readme.md#6-tvtms--translators-versification-traditions-with-methodology-for-standardisation). Rules sit in [versification_mappings](../../Reader/Database/core.md#versification_mappings). Footnote words sit in [ui_versification_text](../../Reader/Database/ui-{iso}.md#ui_versification_text). The edition only names its tradition: [tr_meta.versification_tradition](../../Reader/Database/tr-{code}.md#tr_meta-versification_tradition).

**Pack** (backend, once per edition):

1. Read `versification_tradition` from the [translation file](../Database/translation.md) header.
2. `standard` — `Ref` is already KJV/NRSV. `verse_id` = `book_id * 10000000 + chapter * 10000 + verse * 10 + subverse`. Write [tr_verses](../../Reader/Database/tr-{code}.md#tr_verses) under that id. No mapping row.
3. Any other value must equal a [source_type](../../Reader/Database/core.md#versification_mappings-source_type). Parse `Ref` into a source verse id with the same formula.
4. Find the mapping row with that `source_type` and that [source_verse_id](../../Reader/Database/core.md#versification_mappings-source_verse_id). Store the sentence on [standard_verse_id](../../Reader/Database/core.md#versification_mappings-standard_verse_id).
5. `keep` — one source line, one standard row. `renumber` — same, the badge shows the other number later. `merge` / `concatenation` — several source lines share one standard id, or one source line fills several standard ids. Follow [action](../../Reader/Database/core.md#versification_mappings-action).
6. If [tests](../../Reader/Database/core.md#versification_mappings-tests) is empty, apply the row. If it is filled (`Gen.2:25=Exist & Gen.2:24=Last`), apply the row only when every clause matches this edition's chapter shape. `Exist` = that ref has a sentence. `Last` = that ref is the last verse of its chapter. `&` joins clauses. This is the minority of rows.

**Read** (two columns on screen): [§9](#9-verse-numbers-that-differ). Empty mapping for a verse means the numbers already match. Do not scan TVTMS on the device.

A tradition STEP does not list yet is new core rows (`versification_mappings` + `ui_versification_text`), then a core rebuild. It is not a field on the translation file alone.

---

## Add a translation

**Simple:** a new Bible edition is a new file. Books, Hebrew, Greek, lexicon, names, and numbering rules stay in core.

1. Write the [translation original file](../Database/translation.md): header plus one line per verse.
2. Set `versification_tradition` to `standard` or to an existing `source_type`. Run [Versification engine](#versification-engine) so every sentence is keyed by standard `verse_id`.
3. Write `tr-{code}.sqlite`: one [tr_meta](../../Reader/Database/tr-{code}.md#tr_meta) row, [tr_verses](../../Reader/Database/tr-{code}.md#tr_verses), and `verses_fts` on the plain sentence.
4. Strong tags in the sentence are unpadded [d_strong](../../Reader/Database/core.md#lexicon_entries-d_strong). They are not a second lexicon. `e_strong` and `u_strong` are not written.
5. Ship the file. The app installs it by [Add translation](../../Reader/Database/Managment.md#add-translation). Picker copy comes from `tr_meta`, not from core.

Client install of a file that already exists is [Management](../../Reader/Database/Managment.md#add-translation). This section is the build.

---

## 10. Words added for readability

**Simple:** mark English words the translators added, and optionally fade Greek words missing from one printed edition.

**Data:** [added_for_readability](../../Reader/Database/core.md#original_words-added_for_readability) (1 = supplied word). [editions_bitmask](../../Reader/Database/core.md#original_words-editions_bitmask) (Greek editions; Hebrew is 0).

Two switches: readability marks, and full interlinear (`surface_text` plus [ui_word_glosses.gloss](../../Reader/Database/ui-{iso}.md#ui_word_glosses-gloss)).

---

## 11. Family map

**Simple:** from a person, show parents, partner, and children, and limit that to one book if asked.

**Data:** [proper_noun_relations](../../Reader/Database/core.md#proper_noun_relations) (`parent_male`, `parent_female`, `sibling`, `partner`, `offspring`, plus `qualifier`). Both id columns are indexed so the walk goes up and down.

Recursive walk from the tapped person, a few generations, not the whole Bible. Branch filter keeps offspring and sibling edges. Book filter keeps people who have a [proper_noun_references](../../Reader/Database/core.md#proper_noun_references) hit in that range of [verses](../../Reader/Database/core.md#verses).

Tap a node to re-center. Tap a verse chip to open §7's destination verse.

---

## Shared

- Offline. These files ship with the app or download once.
- §1 and §4 are one popover. §8 and §9 are one verse row.
- A new interface language is a new `ui-` file. A new Bible edition is a new `tr-` file. Core stays as it is.
