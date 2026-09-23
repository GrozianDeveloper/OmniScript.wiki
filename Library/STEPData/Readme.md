# STEP Bible Datasets Reference

Source: [STEPBible/STEPBible-Data](https://github.com/STEPBible/STEPBible-Data) — CC BY 4.0.

**Every screen or export that uses this data must credit "STEP Bible" linked to [www.STEPBible.org](http://www.stepbible.org).**

All files are UTF-8, tab-separated (`.txt`). Two record shapes occur:

- **Single-line records** — one row = one record, identical columns every row (TAGNT, TAHOT, TVTMS).
- **Multi-line ("$") records** — a header line starting with a field, followed by tab-indented sub-record lines. Used by TIPNR. A line starting with `$` opens a new record; lines starting with `–` or a tab are sub-records of the header above them.

This doc is the join-key reference for the on-device files in [library databases](../../Reader/Database/library-db.md): [core](../../Reader/Database/core.md), [tr-{code}](../../Reader/Database/tr-{code}.md), [ui-{iso}](../../Reader/Database/ui-{iso}.md). The files themselves are in [STEPBible](../STEPBible/README.md). Script rules (column → table, Strong normalize, versification tests): [Import](Import.md).

Book shelf numbers (`Gen` = 1 … `Rev` = 92) and the verse-id formula live in core. `books.abbreviation` is the STEP code (`Jhn`, `Psa`, `Ezk`).

### Where a source row lands

| Source | Core (`core.sqlite`) | English UI file (`ui-en.sqlite`) | A Bible edition (`tr-{code}.sqlite`) |
| --- | --- | --- | --- |
| TAGNT, TAHOT | `original_words`, `original_word_morphemes` | `word_glosses` (English gloss; Spanish gloss is `ui-es`, not a second column) | — |
| TBESG, TBESH | `lexicon_entries` (numbers, headword, links) | `lexicon_text` | — |
| TEGMC, TEHMC | `morph_codes` (code and slots) | `morph_text` | — |
| TIPNR | `proper_nouns`, `proper_noun_names`, `proper_noun_references`, `proper_noun_relations` | `proper_noun_text`, `name_text` | — |
| TVTMS | `versification_mappings` | `versification_text` | `meta.versification_tradition` chooses which rows apply |
| A published Bible text | — | — | `verses.text` for that edition only |

Hebrew and Greek stay in one core file. Another interface language or another Bible edition is another file. See the Reader database doc for every column and the feature order.

---

## 1. TAGNT — Translators Amalgamated Greek NT

**Files:** `TAGNT Mat-Jhn` (112,009 lines) + `TAGNT Act-Rev` (125,231 lines) — split only because GitHub caps file size; logically one dataset.
**What it is:** every Greek NT word from NA27/28, TR, SBLGNT, Tyndale, WH, Treg, Byz, THGNT, aligned word-by-word, with which edition(s) contain each word/variant.

### Record shape
Each verse is a block of 3–4 tab-rows, one column per Greek word in that verse, followed by one data-row **per word** for the full tagging:

| Row | Content |
|---|---|
| `# <ref>` | The bare Greek words of the verse, one per column (display row) |
| `#_Translation` | English gloss per word, aligned by column |
| `#_Word=Grammar` | `dStrong=Morph` per word (e.g. `G0976=N-NSF`) |
| `#_Significant variant` | Flags a variant affecting translation |

Then the **per-word detail rows** (the ones the app actually parses), one row per token, columns:

| # | Column | Example | Meaning |
|---|---|---|---|
| 1 | Word & Type | `Mat.1.1#01=NKO` | `<ref>#<word-index>=<editions-flag>` |
| 2 | Greek | `Βίβλος (Biblos)` | Greek word + transliteration |
| 3 | English translation | `[The] book` | Context-sensitive gloss |
| 4 | dStrongs = Grammar | `G0976=N-NSF` | Disambiguated Strong's + Robinson morph code |
| 5 | Dictionary form = Gloss | `βίβλος=book` | Lexical (dictionary) form + lemma gloss |
| 6 | editions | `NA28+NA27+Tyn+SBL+WH+Treg+TR+Byz` | Which printed editions include this exact word |
| 7 | Meaning variants | — | Alternate word here that changes meaning |
| 8 | Spelling variants | — | Alternate spelling, no meaning change |
| 9 | Spanish translation | `Libro` | Parallel Spanish gloss |
| 10 | Sub-meaning | `book` | Disambiguating sense tag |
| 11 | Conjoin word | `#01` | Marks multi-word units (e.g. idioms) sharing one gloss |
| 12 | sStrong+Instance | `G0976` | Simple (non-disambiguated) Strong's number |
| 13 | Alt Strongs | — | Alternative Strong's tagging (cross-reference to other tagged Bibles) |

**Editions flag suffix** on col 1 (`NKO`): `N`=NA27/28 wording, `K`=KJV/TR wording, `O`=other/extra. Lower-case letter = minor variant that likely doesn't change translation. This is what powers **"Translation Transparency" / interlinear word-shedding**.

**Join keys:** `dStrongs` (col 4, before `=`) → `TBESG.eStrong/dStrong`. Morph code (col 4, after `=`) → `TEGMC.Code`.

---

## 2. TAHOT — Translators Amalgamated Hebrew OT

**Files:** 4 files split by book range (Gen-Deu, Jos-Est, Job-Sng, Isa-Mal), 140,041+ lines total.
**What it is:** Westminster Leningrad Codex (via OpenScriptures), corrected from color scans, fully tagged including every prefix/suffix.

### Record shape
Same block pattern as TAGNT (`# ref` / `#_Translation` / `#_Word+Grammar` / `#_Significant variant` display rows), then per-word detail rows with header:

| # | Column | Example | Meaning |
|---|---|---|---|
| 1 | Eng (Heb) Ref & Type | `Gen.1.1#01` | Verse ref + word index |
| 2 | Hebrew | `be.re.Shit (בְּרֵאשִׁ֖ית)` | Transliteration + pointed Hebrew |
| 3 | Transliteration | (embedded in col 2) | |
| 4 | Translation | `in/ beginning` | English gloss (`/` separates morphemes: prefix/root) |
| 5 | dStrongs | `H9003/H7225G` | One tag **per morpheme** (prefix, root, suffix), slash-separated |
| 6 | Grammar | `HR/Ncfsa` | ETCBC-style morph code per morpheme, matching the dStrong order |
| 7 | Meaning Variants | — | Alternate word/meaning here |
| 8 | Spelling Variants | — | Alternate spelling |
| 9 | Root dStrong+Instance | `H7225` | Root word's simple Strong's (drops the disambiguation letter) |
| 10 | Alternative Strongs+Instance | — | Cross-reference tagging |
| 11 | Conjoin word | — | Multi-word unit marker |
| 12 | Expanded Strong tags | — | Full breakdown when default isn't enough |

**Prefix/suffix splitting is the key feature here** — `H9003/H7225G=HR/Ncfsa` means: `H9003` (preposition "in") + `H7225G` (root "beginning"), tagged `HR` (Hebrew, function=preposition/relative) + `Ncfsa` (Noun, common, feminine, singular, absolute). This is the raw material for **"in-the-beginning" interlinear splitting**.

**Join keys:** each `/`-separated dStrong segment → `TBESH.eStrong/dStrong`. Each `/`-separated morph segment → `TEHMC.Code`.

---

## 3. TBESG — Translators Brief Lexicon of Extended Strong's for Greek

**File:** 11,125 lines. Based on corrected Abbott-Smith (fallback: Middle Liddell or STEPBible scholars where AS has no entry).

### Extended Strong's numbering ranges (important — determines ID space in the DB)
| Range | Meaning |
|---|---|
| G0001–G5624 | Original Strong's (minus G3203–G3302, unused) |
| G5627–G5799 | Greek morphology codes (not used as lexicon rows) |
| G5800–G5893 | Greek synonym groups |
| G6000–G6090 | Extra NASB variants |
| G6100–G9979 | Extra Greek from Apostolic Bible Project (LXX-only words, incl. names) |
| G6091–G6099, G9980–G9999 | Extra variants outside NASB/AB |
| G10000–G19999 | Greek transliteration equivalents of Hebrew names (`Abagtha` H0005 → G10005) |
| G20000–G20199 | Words where full LSJ cites LXX but Apostolic Bible doesn't tag them |

### Three parallel numbering systems (same for TBESH)
| System | Purpose |
|---|---|
| **eStrong** | Standard Extended Strong's, aligned to BDB/LSJ subdivisions (OpenScriptures) |
| **dStrong** | Disambiguated — separate number per distinct person/place/sense (e.g. 3 different "Herod"s: `G2264G`, `G2264H`, `G2264I`) |
| **uStrong** | Unified — one number per individual across all their name spellings |

**Stored form drops leading zeros. It does not pad.** Source spellings are not one width, so a padded column cannot round-trip them.

| Source spelling | Where | Stored |
| --- | --- | --- |
| `G0001` | TBESG / TAGNT, 4-digit pad | `G1` |
| `G0976` | same | `G976` |
| `G2264H` | dStrong letter, already 4 digits | `G2264H` |
| `H0122a` | eStrong, lowercase BDB letter `a`–`f` | `H122a` |
| `H0122A` | dStrong, uppercase letter | `H122A` |
| `H2148v` | dStrong after `A`–`Z` is used up (`v` `w` `x` `y` `z`) | `H2148v` |
| `G20001` | this file's extra Greek block (5 digits, no pad) | `G20001` |
| `<07225>` | TTESV Hebrew, 5-digit pad, no `H` | `H7225` |
| `<0976>` | TTESV Greek, 4-digit pad, no `G` | `G976` |

`G00001` is not a STEP spelling. Do not write it. Full case list and the normalize function: [Import](Import.md). A translation tags **dStrong only**. eStrong is the lexicon group. uStrong is joined from [`lexicon_entries.u_strong`](../../Reader/Database/core.md#lexicon_entries-u_strong) to [`proper_nouns.u_strong`](../../Reader/Database/core.md#proper_nouns-u_strong).

### Columns (word-entry rows)
| # | Column | Example | Meaning |
|---|---|---|---|
| 1 | eStrong# | `G0026`, `H0122a`, `G20001` | Base extended number. Hebrew may add lowercase `a`–`f`. No uppercase letter here |
| 2 | Tag relation | `G0001G =`, `H0157H = a Meaning of`, `G0002 = the Greek of` | dStrong, then `=`, then an optional phrase. The phrase's target is column 3, not the phrase text |
| 3 | uStrong | `G0026`, `H0175`, `H0157G`, `G0737 (G0575+G0737)` | One stored id. A parenthetical combination is not a second id. A trailing comma is noise |
| 4 | Greek | `ἀγάπη` | Headword |
| 5 | Transliteration | `agapē` | |
| 6 | Grammar (brief code) | `G:N-F` | Language:Function-Gender (see TEGMC brief codes) |
| 7 | Gloss | `love` | One-word default gloss |
| 8 | Definition | HTML-formatted Abbott-Smith entry with `<ref>` verse citations | Full brief-lexicon article, used for the "tap word" popover body |

### Person/place rows (proper-noun cross-reference block, same file)
TBESG also embeds `$========== PERSON(s)` blocks (identical shape to TIPNR — see §5) for NT-only individuals, linking dStrong → all their name spellings and refs. **In the app, treat these as TIPNR records, not lexicon records** — they don't have a `Definition` column, they have relationship/reference columns instead.

---

## 4. TBESH — Translators Brief Lexicon of Extended Strong's for Hebrew

**File:** 11,736 lines. Based on Abridged BDB (Online Bible) — **note: BDB text itself is "for guidance only", get permission from Online Bible before shipping the abridged definitions commercially.**

Same column shape as TBESG (`eStrong | relation | uStrong | Hebrew | Transliteration | Grammar | Gloss | Definition`), e.g.:

```
H0157   H0157G =        H0157G  אָהֵב   a.hav   H:V   to love: lover   <BDB outline, numbered senses, <br>-separated>
H0157   H0157H = a Meaning of   H0157G   ...    to love: friend   <same outline, different sense>
```

Multiple rows can share one `eStrong` when BDB lists multiple senses (`H0157G`, `H0157H`, …) — this is the disambiguation the "Modernized Lexicon" feature needs instead of flat Strong's.

---

## 5. TIPNR — Translators Individualised Proper Names with all References

**File:** 35,917 lines. Categories: `PERSON(s)`, `PLACE(s)`, `PLACE+PERSON`, `OTHER`. Multi-line `$`-record format.

### Record structure
```
$========== PERSON(s)
<UnifiedName>@<FirstRef>=<uStrong>   <Description>   <Parents M+F>   <Siblings>   <Partners>   <Offspring>   <Tribe/Nation>   #<Summary>   <Type>
– Named    <UniqueName>   <dStrong«eStrong=Heb/Grk>   <Translated name>   <STEP link>   <All refs>
– Group    ...  (same shape, for a group/nation name form)
– Total    <All name spellings>   <All dStrongs>   <All refs>
@Briefest= <one-line>
@Brief=    <one-sentence>
@Short=    <one-paragraph>
@Article=  <full biography — AI-generated, Claude 3>
```

### Header-row columns (apply to every sub-record below it)
| # | Column | Meaning |
|---|---|---|
| 1 | UnifiedName=uStrong | e.g. `Herod@Mat.2.1=G2264G` — name tagged to its first occurrence |
| 2 | Description | One-line role/era description |
| 3 | Parents Male+Female | Father, mother — `(d)` suffix = ancestor of a *descended group*, `(a)` = ancestor (not direct parent), `(f)` = founder |
| 4 | Siblings | Comma-separated unified names |
| 5 | Partners | Spouse(s) |
| 6 | Offspring | Children — **this column + Parents is the entire Family Tree Map dataset** |
| 7 | Tribe/Nation of father | |
| 8 | Summary description | Long-form single paragraph, HTML `<br>` breaks, `<ref=...>` tags |
| 9 | Type | Male / Female / Place-category (see geography categories doc) |

### Sub-record columns (`– Named` / `– Group`)
| # | Column | Meaning |
|---|---|---|
| 1 | Significance | `Named` (individual usage) or `Group` (gentilic/collective usage, e.g. "Herodians") |
| 2 | UniqueName | Disambiguates same-name-different-people, e.g. `Herod@Mat.14.1` |
| 3 | dStrong«eStrong=Heb/Grk | Full tag chain + original-language spelling |
| 4 | Translated name | As it appears in ESV (KJV/NIV noted if it differs) |
| 5 | STEPBible link | Deep link (URL) for cross-reference/verification, not needed on-device |
| 6 | All Refs | Every verse this exact form occurs in, `;`-separated, `a`/`b` suffix disambiguates multiple occurrences in one verse |

### `– Total` row
Rolls up every name-spelling variant + every dStrong + every reference for the *individual* (useful for building the "tap Aaron → every verse" index without re-joining sub-records).

### Description tiers
Four AI-generated (Claude 3) description lengths ship per person/place: `@Briefest`, `@Brief`, `@Short`, `@Article` — map directly to UI zoom levels (popover chip → sheet → full article).

**Join keys:** `uStrong`/`dStrong` ↔ `TBESG`/`TBESH` eStrong (proper nouns share the same numbering space, ranges `G10000+`/Hebrew name ranges). Refs ↔ `TAGNT`/`TAHOT` verse refs.

---

## 6. TVTMS — Translators Versification Traditions with Methodology for Standardisation

**File:** 29,896 lines. Maps every OT/NT verse-numbering difference across English (KJV/NRSV-based standard), Hebrew, Latin, Greek traditions.

### Columns (header row, single-line records)
| # | Column | Example | Meaning |
|---|---|---|---|
| 1 | SourceType | `Greek2`, `Eng-KJV+Hebrew` | Which tradition this row's `SourceRef` numbering follows |
| 2 | SourceRef | `Gen.3:1!a` | Verse (and subverse, `!a`/`!b`) in that source tradition |
| 3 | StandardRef | `Gen.2:25` | Corresponding reference in Standard (KJV/NRSV) versification |
| 4 | Action | `Keep verse`, `Renumber verse`, `Renumber verse*`, `Concatenation`, `MergedPrev verse`, `MergedNext verse`, `DividedPrev verse`, `IfEmpty verse`, `CopiedFrom verse`, `MovedFrom verse`, `Psalm title`, `Renumber title` | A trailing `*` means this tradition also changes verse order (Exo.20:13–15). There is no action named `Merge verse` |
| 5 | NoteMarker | `Nec. (25)^` / `Opt.` / `Acd.` | Necessary / Optional / Academic footnote marker |
| 6 | Reversification Note | `%As normal in this Bible...%` | Human-readable footnote template (`%...%` = variable text) |
| 7 | Versification Note | `2:25b-3:1 %in most Bibles%` | Note for displaying alternate numbering inline |
| 8 | Ancient Versions | `(Hebrew=2:25 • Latin=2:25 • Greek=2:25 / 3:1a)` | Same verse's number in each tradition, one string |
| 9 | Tests | `Gen.2:25=Exist & Gen.2:24=Last` | Apply the row only when every clause is true. Operators: `Exist`, `NotExist`, `Last`, `>` (more words), `<` (fewer words), `<Ref*2` (fewer than twice the words). `&` joins clauses. `Ref.1:30.2` is a subverse |

The expanded table (after `#DataStart(Expanded)`) is what the script reads. The condensed `$` section above it is the same facts for a person. Parse only the expanded rows. Rules: [Import](Import.md#tvtms).

---

## 7. TEGMC / TEHMC — Expansion of Greek / Hebrew Morphology Codes

**Files:** TEGMC + TEHMC, ~850 KB combined. Two sections each:

### Brief lexical codes (used in TBESG/TBESH col 6)
Form: `Language:Function-Gender-Type`, e.g. `G:N-F` = Greek Noun Feminine. `N:` prefix = "Name" (proper noun, language-agnostic). `+` joins two words tagged under one Strong's; `/` separates alternate parses for the same word (e.g. Noun-or-Adverb).

### Full parse codes (used in TAGNT/TAHOT col 4/6 grammar strings)
Table of `Code → Function=...; Tense=...; Voice=...; Mood=...; Person=...; Number=...` plus a plain-English label and a one-line semantic gloss. Example:

| Code | Expansion |
|---|---|
| `V-AAI-3S` | Function=Verb; Tense=Aorist; Voice=Active; Mood=Indicative; Person=3rd; Number=Singular → *"Verb Aorist Active Indicative 3rd Singular"* → *"an ACTION that happened — by a person or thing being discussed"* |
| `HVqp3ms` | Function=Verb; Stem=Qal (Simple, Active); Form=Perfect (Past/present, Indicative); Person=3rd; Gender=Masculine; Number=Singular → *"performing an ACTION OR ACTIVITY that is done completely in the past or present by a male person or thing being discussed"* |

Three output layers per code: **raw code** (`V-AAI-3S`) → **grammatical label** (for study-mode users) → **plain-English sentence** (for lay readers). This maps directly to a Simple/Advanced toggle in the Word Detail popover.

---

## 8. Not yet used, but on the roadmap

| Dataset | Status | Notes |
|---|---|---|
| TTESV | Available (CC BY-NC — **non-commercial only**) | Translation tags for ESV; not needed once TAGNT/TAHOT cover original-language tagging |
| TFLSJ | Available | Full (not brief) LSJ — optional "go deeper" link from the Greek lexicon popover |
| TOTHT | Superseded by TAHOT for this app | Older OT tagging format, kept for reference only |
| TAGOT, TFBDB, TOTMM, TNTMM, TBCWG | Listed as "coming" upstream | Not released yet — do not build against these |

---

## Licensing checklist for the app
- Every screen showing TAGNT/TAHOT/TBESG/TBESH/TIPNR/TVTMS/TEGMC/TEHMC content: credit "STEP Bible" → `www.STEPBible.org`.
- TBESH brief definitions derive from Online Bible's Abridged BDB — confirm permission before commercial release (README flags this explicitly; the CC BY 4.0 grant from STEPBible doesn't override Online Bible's own terms).
- TTESV is CC BY-**NC** — do not use it if the app is ever sold commercially, even though the rest of the corpus is CC BY.
