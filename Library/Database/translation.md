# Translation original file

One Bible edition before it is packed into `[tr-{code}.sqlite](../../Reader/Database/tr-{code}.md)`. One file, one edition. Core is not rewritten. Pack steps: [Add a translation](../Features/Bible.md#add-a-translation).

Small on purpose: the same token is repeated once per word. Parse is a scan, not a tree.

## Header (once, required)


| Field                     | Value                                                                                                                     | Lands in                                                                                                |
| ------------------------- | ------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `code`                    | Short id, same as the filename (`KJV` → `tr-kjv.sqlite`)                                                                  | `[tr_meta.code](../../Reader/Database/tr-{code}.md#tr_meta-code)`                                       |
| `language`                | ISO 639-1 of the sentences                                                                                                | `[tr_meta.language](../../Reader/Database/tr-{code}.md#tr_meta-language)`                               |
| `name`                    | Picker title, in this edition's language                                                                                  | `[tr_meta.name](../../Reader/Database/tr-{code}.md#tr_meta-name)`                                       |
| `method_scale`            | Integer 0…100 (word-for-word … thought-for-thought). Chosen here, not computed                                            | `[tr_meta.method_scale](../../Reader/Database/tr-{code}.md#tr_meta-method_scale)`                       |
| `short_description`       | One line under the name                                                                                                   | `[tr_meta.short_description](../../Reader/Database/tr-{code}.md#tr_meta-short_description)`             |
| `versification_tradition` | `standard`, or a `[versification_mappings.source_type](../../Reader/Database/core.md#versification_mappings-source_type)` | `[tr_meta.versification_tradition](../../Reader/Database/tr-{code}.md#tr_meta-versification_tradition)` |
| `license_note`            | Rights line. Empty when none                                                                                              | `[tr_meta.license_note](../../Reader/Database/tr-{code}.md#tr_meta-license_note)`                       |




## Verse line (one per verse, required)

`{Ref} {Text}`

`Ref` is the only address of this sentence. `standard` tradition: STEP ref in KJV/NRSV numbering (`Jhn.3.16`, `Gen.2.25`, subverse `Gen.2.25!b`). Any other tradition: the ref as that tradition numbers it. The packer turns `Ref` into `[tr_verses.verse_id](../../Reader/Database/tr-{code}.md#tr_verses-verse_id)` (= `[verses.id](../../Reader/Database/core.md#verses-id)`). See [Versification engine](../Features/Bible.md#versification-engine).

`Text` is the sentence plus the markup below. It is stored as `[tr_verses.text](../../Reader/Database/tr-{code}.md#tr_verses-text)`. Search indexes the sentence with markup removed.

Do not write the verse's own book, chapter, or number again inside `Text`. The badge on screen reads `[verses.verse](../../Reader/Database/core.md#verses-verse)` / `[verses.subverse](../../Reader/Database/core.md#verses-subverse)`, or the other tradition's number from [versification](../Features/Bible.md#9-verse-numbers-that-differ).

A missing verse line means this edition has no sentence there.

## Not in this file

Already in the database, once:


| Data                                               | Where                                                                                                                            |
| -------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Book codes (`Jhn`, `1Co`) and every standard verse | `[books.abbreviation](../../Reader/Database/core.md#books-abbreviation)`, `[verses](../../Reader/Database/core.md#verses)`       |
| Localized shortcut labels                          | `[ui_book_names.abbreviation](../../Reader/Database/ui-{iso}.md#ui_book_names-abbreviation)`                                     |
| Hebrew / Greek tokens                              | `[original_words](../../Reader/Database/core.md#original_words)`                                                                 |
| Sense, person, family                              | `[lexicon_entries](../../Reader/Database/core.md#lexicon_entries)`, `[proper_nouns](../../Reader/Database/core.md#proper_nouns)` |
| Name occurrences                                   | `[proper_noun_references.verse_id](../../Reader/Database/core.md#proper_noun_references-verse_id)`                               |
| Dictionary cites                                   | `[ui_lexicon_text.definition_html](../../Reader/Database/ui-{iso}.md#ui_lexicon_text)` (`ref` → verse chip)                      |
| Numbering rules                                    | `[versification_mappings](../../Reader/Database/core.md#versification_mappings)`                                                 |


A translation does not carry a shortcut catalog, and it does not repeat those references so that "every translation has every cite." [Bible shortcuts](../Features/Bible.md#7-bible-shortcuts) resolve through `books` + the verse-id formula. Edition notes that point at another verse are the optional `x` markup below, and only where this publisher wrote a cite.

## Markup inside `Text`



### Strong `G` / `H` — `d_strong` only, no leading zeros

Write the disambiguated number on a word when this edition is aligned to a sense.

Format: `{G|H}{Number}{Letter?}`
Examples: `G1`, `G26`, `G2264H`, `H7225G`


| Piece    | Rule                                                                                           |
| -------- | ---------------------------------------------------------------------------------------------- |
| Language | `G` Greek, `H` Hebrew                                                                          |
| Number   | Integer, no `0` before it. `G1`, never `G0001`                                                 |
| Letter   | STEP sense/person split when there is one (`H` in `G2264H`). Omit when the source has no split |


`G0001` and `G1` are the same number. STEP pads to 4 digits so the column lines up. That padding is not data. Dropping it saves 1–3 bytes on every tagged word under 1000, and nothing on 4-digit numbers. Extended numbers (`G10005`) are already unpadded. The lexicon stores the same spelling, so the token equals `[lexicon_entries.d_strong](../../Reader/Database/core.md#lexicon_entries-d_strong)` with no rewrite at read time.


| System     | In this file? | Why                                                                                                                                                                                                         |
| ---------- | ------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `d_strong` | Yes           | One sense, one person-spelling. Unique. Join key                                                                                                                                                            |
| `e_strong` | No            | Shared by every sense of the headword. Three Herods collapse                                                                                                                                                |
| `u_strong` | No            | One person across spellings. Derived: `[lexicon_entries.u_strong](../../Reader/Database/core.md#lexicon_entries-u_strong)` → `[proper_nouns.u_strong](../../Reader/Database/core.md#proper_nouns-u_strong)` |


A classic Strong number with no letter is still written unpadded (`G26`). It matches the `d_strong` that has no suffix, or the `e_strong` group when the edition never split the sense. Do not invent a letter.

### Cite `x`

Format: `x{Ref}`
Example: `xJhn.3.16`

Optional. A note in this edition pointing at another verse. `Ref` uses the same shape as the verse line. Resolved with `[books.abbreviation](../../Reader/Database/core.md#books-abbreviation)` and the verse-id formula. Not a second copy of the canon.

### Image `i`

Format: `i{Loading}{Cache}{Backend}{Width}{File}`
Example: `ipd800firstCentury` — preload, disk, default backend, width 800, file `firstCentury`. `idfirstCentury` — lazy, default cache, default backend, layout width.


| Piece   | Values                                                      |
| ------- | ----------------------------------------------------------- |
| Loading | empty = lazy, `p` = preload                                 |
| Cache   | empty = ram, `d` = disk (`StoredFileName` = File)           |
| Backend | empty = magekit.io. Uppercase. Cannot end with a digit      |
| Width   | empty = layout fit, integer = that width, `0` = image width |
| File    | Cannot start with a digit                                   |




### Video `v`

Format: `v{Provider}:{ID}`
Example: `v:xyz123` — YouTube `xyz123`


| Piece    | Values                        |
| -------- | ----------------------------- |
| Provider | empty = YouTube, `r` = RuTube |
| ID       | String                        |




### Text style `s`

Format: `s{Font}{Style}`
Example: `s` — body. `sTi` — title, italic


| Piece | Values                                                                                                                           |
| ----- | -------------------------------------------------------------------------------------------------------------------------------- |
| Font  | empty = body, `T` title, `T2` title2, `T3` title3, `H` header, `S` subheader, `C` caption, `F` footnote. Always uppercase letter |
| Style | optional: `i` italic, `_` underline, `m` monospaced                                                                              |


