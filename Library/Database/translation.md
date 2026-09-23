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

## Markup inside `Text`



### Strong `G` / `H` 

Write the disambiguated number on a word when this edition is aligned to a sense. The token equals `[lexicon_entries.d_strong](../../Reader/Database/core.md#lexicon_entries-d_strong)`. Normalize rules: [Import](../STEPData/Import.md#strong).

Grammar: `G` or `H`, then a decimal with no leading zero, then one letter or none.

`[GH][1-9][0-9]{0,4}[A-Za-z]?`

The letter keeps STEP's case. Uppercase and lowercase are different ids.


| Write                      | Do not write             | Case                                                                                |
| -------------------------- | ------------------------ | ----------------------------------------------------------------------------------- |
| `G1G`                      | `G0001G`, `G00001`, `G1` | Alpha. The letter is required. `G1` is not this row                                 |
| `G1H`                      | `G0001H`                 | ah! Same digits as Alpha, other letter                                              |
| `G976`                     | `G0976`, `<0976>`        | book. No letter in the source, so none here                                         |
| `G2264G` `G2264H` `G2264I` | `G2264`                  | three Herods. Greek person letters start at `G`                                     |
| `G2`                       | `G0002`, `H175`          | Aaron in Greek. `H175` is his `u_strong`, not this tag                              |
| `G20001`                   | `G020001`                | extra Greek. Already five digits. Nothing to strip                                  |
| `H9003`                    | `H09003`                 | prefix ב. Four digits, no letter                                                    |
| `H7225G`                   | `H7225`, `{H7225G}`      | beginning. `H7225H` is the other sense (best)                                       |
| `H122A`                    | `H0122A`, `H122a`        | dStrong. `H122a` is the eStrong (lowercase `a`–`f`) and is not written in this file |
| `H1254A`                   | `H1254a`                 | to create. `H1254B` is to fatten, a different eStrong, not a child of this row      |
| `H157H`                    | `H0157H`, `H157G`        | friend. `H157G` is the parent (`a Meaning of`), not the tag                         |
| `H430G`                    | `H0430G`, `H3068G`       | Elohim. `H3068G` is `u_strong` (a name of YHWH)                                     |
| `H2148v`                   | `H2148V`                 | letter after `Z`. `v` `w` `x` `y` `z` stay lowercase                                |



| Piece    | Rule                                                                           |
| -------- | ------------------------------------------------------------------------------ |
| Language | `G` Greek, `H` Hebrew                                                          |
| Number   | Decimal, no `0` before it                                                      |
| Letter   | The source dStrong's one letter, same case. Omit only when the source has none |


Zero-padding is not stored. STEP itself uses three different pads: lexicon/TAGNT/TAHOT are 4 digits (`G0001`), this file's extra Greek is already 5 (`G20001`), TTESV Hebrew tags are 5 digits and have no prefix (`07225`). One padded width cannot hold all three. `G00001` is not a STEP number.


| System     | In this file? | Why                                                                                                                                                                                |
| ---------- | ------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `d_strong` | Yes           | One sense, one person-spelling. Unique                                                                                                                                             |
| `e_strong` | No            | Shared by every sense. Lowercase `a`–`f` lives only on eStrong                                                                                                                     |
| `u_strong` | No            | Joined from `[lexicon_entries.u_strong](../../Reader/Database/core.md#lexicon_entries-u_strong)` to `[proper_nouns.u_strong](../../Reader/Database/core.md#proper_nouns-u_strong)` |




### Image `i`

Format: `i{Loading}{Cache}{Backend}{Width}{File}`
Example: `ipd800firstCentury` — preload, disk, Backend=default, Width=800, File=`firstCentury`. `idfirstCentury` — lazy, default cache, default backend, layout width.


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


