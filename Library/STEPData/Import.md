# Import

Build `core.sqlite`, `ui-en.sqlite`, and each `tr-{code}.sqlite` from [STEPBible](../STEPBible/README.md). Column meanings: [datasets](Readme.md). On-device columns: [core](../../Reader/Database/core.md), [edition](../../Reader/Database/tr-{code}.md), [interface](../../Reader/Database/ui-{iso}.md). Edition source file: [translation](../Database/translation.md).

Skip a line until the column header of that file has been passed (`Word & Type`, `eStrong#`, `SourceType`, or `#DataStart(Expanded)`). `$========== PERSON(s)` blocks inside TBESG are TIPNR rows, not lexicon rows.

## Strong

One stored spelling in every table and in the translation file. Leading zeros are not stored. The letter's case is stored.

```
store(raw):
  take the first Strong token only          # "G0737 (G0575+G0737)" → G0737
  drop a trailing comma
  drop wrappers "{ }" "+" "\"
  if the token is only digits:          # TTESV has no G/H
      5 digits → prefix H               # <07225>
      4 digits → prefix G               # <0976>
  match ^([GH])([0-9]+)([A-Za-z]?)$
  return prefix + decimal(digits) + letter  # decimal strips leading zeros; letter unchanged
```

Reject anything else (two letters, a `_A` instance mark, an empty token).

| Source | Stored | Why this row exists |
| --- | --- | --- |
| `G0001G` | `G1G` | Alpha. Same eStrong as the next row |
| `G0001H` | `G1H` | ah! Not Alpha. Letter starts at `G` when eStrong has no `a`/`b` |
| `G0976` | `G976` | book. No letter |
| `G2264G` `G2264H` `G2264I` | `G2264G` `G2264H` `G2264I` | three Herods. 4 digits, nothing to strip |
| `G0002` u=`H0175` | d `G2`, u `H175` | Greek of a Hebrew person. uStrong crosses language |
| `G20001` | `G20001` | extra Greek in this file (header says G10000–G20199; this copy runs G20001–G21502). Already 5 digits |
| `H9003` | `H9003` | prefix ב. No letter |
| `H7225G` | `H7225G` | רֵאשִׁית "beginning". Sibling sense is `H7225H` "best" |
| `H0122a` / d `H0122A` | e `H122a`, d `H122A` | lowercase `a`–`f` is eStrong (BDB). Uppercase is dStrong. Not the same string |
| `H1254a` / `H1254A` | e `H1254a`, d `H1254A` | "to create". `H1254b` / `H1254B` is "to fatten", not a child sense |
| `H0157H` = a Meaning of, u `H0157G` | d `H157H`, u `H157G`, parent = that row | the only relation that sets `parent_id` |
| `H0430G` = a Name of, u `H3068G` | d `H430G`, u `H3068G`, parent null | Elohim points at YHWH. Do not set u to `H430` |
| `H2148v` | `H2148v` | letter after `Z`. Also `w` `x` `y` `z`. Keep lowercase |
| `H0001H` u `H2438H,` | u `H2438H` | drop the comma. A list is still the first token |
| `{H7225G}` | `H7225G` | braces mark the root morpheme |
| `H9003/{H7225G}` | two ids | slash is morpheme order, not part of the id |
| `{H8423}+` | `H8423` | `+` means this tag also covers the next Hebrew word |
| `G5207_A` | not a dStrong | sStrong instance inside the verse. The dStrong is the other column (`G5207`) |
| `<07225>` | `H7225` | TTESV Hebrew, 5-digit pad, no prefix, no letter. Do not invent a letter |
| `<0976>` | `G976` | TTESV Greek, 4-digit pad |
| `G00001` | reject | not a STEP form. Greek pad is 4 digits (`G0001`) |

`d_strong` is unique. `e_strong` is not. `u_strong` is not.

## Lexicon → `lexicon_entries` + `ui_lexicon_text`

Word rows only: line matches `^[GH][0-9]`.

| Source column | Lands in |
| --- | --- |
| eStrong | [`e_strong`](../../Reader/Database/core.md#lexicon_entries-e_strong) via `store` |
| token before `=` | [`d_strong`](../../Reader/Database/core.md#lexicon_entries-d_strong) via `store` |
| uStrong, first token | [`u_strong`](../../Reader/Database/core.md#lexicon_entries-u_strong) via `store` |
| phrase `a Meaning of` | [`parent_id`](../../Reader/Database/core.md#lexicon_entries-parent_id) = row whose `d_strong` is this uStrong. Every other phrase leaves `parent_id` empty |
| Greek / Hebrew | [`headword`](../../Reader/Database/core.md#lexicon_entries-headword) |
| Transliteration | [`transliteration`](../../Reader/Database/core.md#lexicon_entries-transliteration) |
| Morph | [`morph_codes.code`](../../Reader/Database/core.md#morph_codes-code), then `brief_morph_code_id` |
| Gloss | [`ui_lexicon_text.gloss`](../../Reader/Database/ui-{iso}.md#ui_lexicon_text) in `ui-en` |
| Definition | [`ui_lexicon_text.definition_html`](../../Reader/Database/ui-{iso}.md#ui_lexicon_text). `<ref='Jhn.3.16'>` becomes a verse chip |

TBESG language = Greek. TBESH language = Hebrew. Aramaic lines (`in Aramaic of`) stay on the Hebrew lexicon.

Relation phrases seen, none of them except `a Meaning of` set `parent_id`:

`the Greek of`, `a Name of`, `a Meaning of`, `a Spelling of`, `a Form of`, `a form of`, `a Part of`, `a Combination of`, `combination of`, `a Group member of`, `a group of`, `in Aramaic of`, `in Hebrew of`.

## TAGNT / TAHOT → `original_words` + morphemes

Detail rows only.

| Test | File |
| --- | --- |
| `^(Mat\|Mrk\|…)\.[0-9]+\.[0-9]+#[0-9]+=` | TAGNT. Column 4 is `dStrong=Morph` (`G2424G=N-GSM-P`, `G0976=N-NSF`) |
| same, Hebrew refs | TAHOT. Column 5 is morphemes (`H9003/{H7225G}`). Column 6 is morphs in the same order (`HR/Ncfsa`) |

One `original_words` row per detail line. One `original_word_morphemes` row per slash piece. `lexicon_entry_id` matches stored `d_strong`.

Display rows are not imported as words:

| Row | Use |
| --- | --- |
| `# Mat.1.1` | ignore |
| `#_Word=Grammar` `H1732\|G1138«G1138=N-GSM-P` | ignore. `H…\|` is the Hebrew equivalent, `«` splits dStrong from eStrong. The detail row already has the dStrong |
| `sStrong+Instance` `G5207_A` | ignore. `_A` / `_B` is the occurrence, not a letter on dStrong |

TAGNT editions → [`editions_bitmask`](../../Reader/Database/core.md#original_words-editions_bitmask): NA28=1, NA27=2, Tyn=4, SBL=8, WH=16, Treg=32, TR=64, Byz=128. TAHOT bitmask = 0.

English gloss column → `ui_word_glosses` in `ui-en`. Spanish column → `ui-es`, not a second column on the word.

## TIPNR → names

Header `Name@Gen.1.1=G2264G`: `unified_name` is the part before `=`. `u_strong` is `store` of the part after `=`.

Sub-row `dStrong«eStrong=Hebrew/Greek`: `d_strong` and `e_strong` via `store`. Refs are standard verse ids. `a`/`b` on a ref → [`occurrence`](../../Reader/Database/core.md#proper_noun_references-occurrence) 1 / 2, else 0.

`@Briefest` `@Brief` `@Short` `@Article` → `ui_proper_noun_text` in `ui-en`.

## TVTMS

Read rows after `#DataStart(Expanded)` until the line is not `SourceType` + a ref.

| Source | Lands in |
| --- | --- |
| SourceType | [`source_type`](../../Reader/Database/core.md#versification_mappings-source_type). A translation's `versification_tradition` must equal one of these, or `standard` |
| SourceRef, StandardRef | verse ids. `Gen.3:1!a` → subverse 1. `Gen.3:1!b` → subverse 2. No `!` → subverse 0. A range (`Gen.2:25-3:1`) is one row whose standard side spans those ids; keep the range text on the row |
| Action | [`action`](../../Reader/Database/core.md#versification_mappings-action). Map the words, and keep a trailing `*` on the token (`Renumber verse*` → `renumber*`). `*` means this tradition also changes verse order |
| NoteMarker | `Nec.`→`necessary`, `Opt.`→`optional`, `Acd.`→`academic`. The rest of the cell is `note_marker` |
| Tests | stored as written. Empty → always apply |
| Reversification Note, Versification Note, Ancient Versions | `ui_versification_text` in `ui-en` |

### Tests

Every clause must be true. `&` separates clauses.

| Clause | True when |
| --- | --- |
| `Gen.2:25=Exist` | that verse number has text |
| `Gen.2:25=NotExist` | it has no text, and the chapter did not already end |
| `Gen.2:25=Last` | it is the last verse of the chapter |
| `Gen.6:1.2=Exist` | subverse index 2 exists (0 is the text every Bible has) |
| `Gen.6:1.2=NotExist` | fewer than that many subverses |
| `Gen.6:1>Gen.6:2` | the first ref has more words than the second |
| `Gen.6:1<Gen.6:2` | fewer words |
| `Gen.1:30<Gen.1:29*2` | fewer words than twice the second ref |

`TextBeforeV1` (condensed section only): canonical text sits before verse 1. A psalm title.

## Translation file → `tr-{code}.sqlite`

Spec: [translation.md](../Database/translation.md). `d_strong` inside `Text` must already be the stored form (`G1G`, not `G0001G`, not `G00001`). The packer does not pad and does not strip a second time.

`versification_tradition` = `standard`, or a `source_type` from this import. `standard` skips TVTMS. Any other value resolves `Ref` through `versification_mappings` and writes [`tr_verses.verse_id`](../../Reader/Database/tr-{code}.md#tr_verses-verse_id) as the standard id.
