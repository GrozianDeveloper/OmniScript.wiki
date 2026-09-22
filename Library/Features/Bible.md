# Text

## Format

- Color assosiated with character
Read more: [Character](./Character.md#character-assosiated-color)

# Bible App — Feature Implementation Guide

Cross-references: dataset columns → `STEP-datasets.md`; on-device tables → `mobile-db.md`. Every feature below is single-Swift-codebase (SwiftUI + Skip Lite → Android), with platform-specific notes called out where they diverge.

---

## 1. Word Details Popover

**Data:** `original_words` + `original_word_morphemes` + `lexicon_entries` + `morph_codes` (`mobile-db.md` §original_words…morph_codes).

**Flow:** tap a word → resolve `verse_id` + `word_index` → single indexed query joins morpheme(s) → lexicon → morph code. Hebrew words may return 2–3 morphemes (prefix/root/suffix); render as a small horizontal strip of chips, one per morpheme, each independently tappable to re-open the popover scoped to that morpheme.

**UI:** a `.popover`/sheet with three sections, matching the three plain-English tiers already stored in the data:
1. Header — headword, transliteration, one-line gloss.
2. Grammar — `morph_codes.plain_gloss` by default; a small "Advanced" toggle swaps in `plain_label` then raw `code` (Deep Morphological Breakdown, §4, is this same popover in its expanded state — don't build two components).
3. Lexicon — `definition_html` rendered via `AttributedString(html:)` (strip `<ref=...>` tags into tappable verse chips rather than plain links).

If the morpheme's `lexicon_entry_id` also has a `proper_nouns` row (via the shared uStrong space), show a "This is a name — see [Name]" chip instead of/alongside the lexicon body → routes into §2.

**Platform:** SwiftUI `.popover` on iPad/Mac (anchored to the word), a bottom sheet on iPhone/Android (Skip Lite maps `.sheet` to a Material bottom sheet automatically). Popover content must respect Dynamic Type — this is why grammar/gloss/definition are three separately-sized text blocks, not one flowed paragraph.

---

## 2. Name Standardization

**Data:** `proper_nouns` / `proper_noun_names` / `proper_noun_references` (`mobile-db.md`).

**Flow:** the Word Details popover, when the tapped word is a proper noun, shows the `briefest` string inline and a "Full profile" button. Tapping opens a Name Detail screen showing `brief` → `short` → `article` progressively (accordion, not all expanded at once — `article` text can be long).

**Cross-identity handling:** because `dStrong` disambiguates (e.g. three Herods), the popover must show *which* Herod based on the `verse_id` it was tapped from — resolve via `proper_noun_references.verse_id = <this verse>`, not just by name string. This is the whole point of TIPNR's disambiguation; a naive "search by English name" would merge them.

**"Every verse this person appears in":** query `proper_noun_references` for every `proper_noun_names` row belonging to this `proper_noun_id`, unioned across all name-spellings (a person can be "Simon", "Peter", "Cephas" — the `– Total` sub-record in TIPNR already rolls this up).

---

## 3. Modernized Lexicon (replacing flat Strong's)

**Data:** `lexicon_entries` (`STEP-datasets.md` §3–§4).

This isn't a separate screen — it's the lexicon body inside §1's popover, plus a standalone **Lexicon Browser** (alphabetical/Strong's-number list, searchable) for users who want to study words independent of a specific verse. Key implementation point: **never key UI state off a bare Strong's number** (`G0026`) — always resolve to `lexicon_entries.id` first, since a bare number can be ambiguous (multiple disambiguated senses share one `e_strong`). The Lexicon Browser groups by `e_strong` and shows each `d_strong` sense as a sub-row when there's more than one.

---

## 4. Deep Morphological Breakdown

Implemented as the "Advanced" state of §1's Grammar section — see there. The only additional UI is a compact **parse-string legend** (tap `V-AAI-3S` → inline expansion showing `Verb · Aorist · Active · Indicative · 3rd · Singular`, color-coding each part) so users learn the code system over time instead of only ever seeing the translated sentence.

---

## 5. Translation Selection

**Data:** `translations.method_scale`, `short_description` (`mobile-db.md`).

**UI:** the translation picker list shows, under each translation's name, its one-line description plus a small horizontal indicator: a track from **word-to-word** to **thought-to-thought** with a dot at `method_scale`. This is a static, curated value per translation (not derived from STEP data — set once when a translation is added to the catalog) but stored the same as everything else so the UI code doesn't special-case it.

Keep the indicator purely visual + a `VoiceOver` label ("word-for-word translation" / "balanced" / "thought-for-thought translation") — don't rely on position alone for accessibility.

---

## 6. Sophisticated Original-Language Semantic Search

**Data:** `lexicon_entries` FTS5 index (`gloss` + stripped `definition_html`) joined through `original_word_morphemes` → `original_words` → `verses` (`mobile-db.md`).

**Flow:** user searches "agape love" → FTS5 match against `lexicon_entries` → collect matching `lexicon_entry_id`s → join to every `original_word_morphemes` row with that id → join to `verses` → for display, join to whichever `translation_id` the user is currently reading, **not** to the original-language translation, so results show the user's own Bible text with the matched original word highlighted inline. This is what delivers "search a Greek root, see it regardless of English/Russian wording."

Because this crosses ~150k word rows, the query must go lexicon → morpheme → word (small result set) rather than word → lexicon (full scan); index `original_word_morphemes.lexicon_entry_id` accordingly (already specified in `mobile-db.md`).

**Search-in-progress UX:** debounce input, run against FTS5 only (never a `LIKE '%...%'` scan) — this stays fast even on older Android devices via Skip Lite's SQLite binding.

---

## 7. Speaker Highlighting (Multi-Character)

**Data:** `speakers`, `speaker_spans` (`mobile-db.md`) — **flagged data gap**: no STEP dataset provides speaker attribution. Options, in order of effort: (a) manually tag major speakers for a first release (God, Jesus, named prophets/apostles) using the reading screen itself as the tagging tool in a debug build; (b) license/find an existing open speaker-attribution dataset and import it as another `speaker_spans` seed table; (c) crowd-source via the Article-editing UI, treating a "speaker tag" as a special article-block annotation type.

**Rendering:** `speaker_spans` resolves to word-index ranges; the reading screen's text renderer (the same `TextViewModel` from `text-editor-kit`) applies `speaker.color_hex` as a foreground/background tint per span, exactly like a `selectionHighlightColor` on an `ArticleBlock` — reuse that pipeline rather than building a second one. Colors are looked up once per `speaker_id` and cached, so they stay visually consistent across every book/chapter without per-verse recomputation.

**Accessibility:** color alone must not carry the only signal — add an optional "speaker label" toggle (small caption above each speaker change) for colorblind users / VoiceOver, which reads the speaker name aloud before the span's text.

---

## 8. Bible Shortcuts (verse references)

**Data:** `books` (for the abbreviation → `osis_code` lookup), `verses`.

**Flow:** a lightweight parser recognizes reference-shaped text (`Jhn 3:16`, `1 Cor 13`, `Gen.1.1-2.3`) anywhere it appears — search bar, article text, pasted text, even the system share sheet via an iOS/macOS **Share Extension** and an Android equivalent (Skip Lite: an Android `Intent` filter) — and turns it into a tappable/navigable link resolving straight to a `verses` row. Reuse the same abbreviation table that TAGNT/TAHOT/TIPNR references already use (`STEP-datasets.md` Data-format note) so parsing and data are never out of sync.

**Platform-specific entry points:** iOS Shortcuts app action ("Open verse in [App]"), macOS Services menu item (select a reference anywhere on the Mac → right-click → "Open in [App]"), Android equivalent via App Actions/Shortcuts API.

---

## 9. Multiple Translations

Covered structurally in `mobile-db.md` (`translations` / `translation_verses`). Feature-level UI: a translation switcher accessible without leaving the reading screen (toolbar picker), and a **side-by-side / interlinear stacked mode** reusing the same verse-row layout as Translation Comparison (§10) but with the *user's chosen* translations instead of Standard-vs-tradition columns.

---

## 10. Translation Comparison

**Data:** `versification_mappings` (`STEP-datasets.md` §6, `mobile-db.md`).

**Flow:** resolving "which verse in Translation B corresponds to verse N in Translation A" is **not** always a 1:1 `verse_id` match — it can be a merge, split, or renumber. Algorithm:
1. Look up `standard_verse_id = N`.
2. Query `versification_mappings` for rows where `standard_verse_id = N` and `source_type` matches Translation B's tradition (each translation's catalog entry needs a `tradition` tag — Hebrew/Latin/Greek/Eng-KJV — added alongside `method_scale`).
3. Apply `action`: `keep` → same verse; `merge`/`concatenation` → span multiple `translation_verses` rows into one display block; `renumber` → show the alternate number as a small superscript badge (from `versification_note`) rather than silently reflowing, so users aren't confused why "verse 25" in one column lines up with "verse 1" in another.
4. Only evaluate `tests` (the conditional rule string) when present — the vast majority of verses skip straight from step 1 to a trivial `keep`.

**UI:** parallel scrolling columns, locked together by `standard_verse_id`, not by row index — this is the detail that makes Psalms/Malachi (the traditions' worst offenders) actually align.

---

## 11. Highlight Words Added for Readability (Interlinear / Translation Transparency)

**Data:** `original_words.added_for_readability`, `editions_bitmask` (`mobile-db.md`).

**UI:** an interlinear toggle on the reading screen renders each translated word with a subtle underline/italic style when its backing `original_words` row has `added_for_readability = true` (no original-language anchor) — e.g. English "is" inserted where Hebrew has no copula. A second, independent toggle shows the **gloss column** beneath each original word (the classic interlinear look) for users who want the full word-by-word view rather than just the readability markers inline.

Keep these as two separate toggles (transparency markers vs. full interlinear layout) — most users studying a single passage want the first without the visual weight of the second.

---

## 12. Family Tree Map

**Data:** `proper_noun_relations`, filtered via `proper_noun_references` → `verses` (`mobile-db.md`).

**Graph construction:** `proper_noun_relations` is a self-referencing edge list (`parent_male/parent_female/sibling/partner/offspring`). Build the visible graph with a **recursive CTE** rooted at the tapped person, walking both directions (ancestors via `related_proper_noun_id`, descendants via `proper_noun_id`) up to a configurable depth — don't materialize the whole-Bible tree in memory at once; it's large and most views only need a few generations either side.

**Filters:**
- *Branch* (e.g. "only David's branch"): re-root the recursive CTE at that person and only traverse `offspring`/`sibling` edges downward.
- *Text range* (e.g. "who begat whom in Luke 3"): pre-filter the edge list to only `proper_noun_relations` rows whose `proper_noun_id` has a `proper_noun_references` hit inside the given book/chapter/verse range, then lay out only that induced subgraph.

**Rendering:** a custom force-directed or generation-ranked layout (SwiftUI `Canvas`, not a third-party graph library, to keep Skip Lite parity) — generation rank comes for free from CTE depth, so a simple layered/tree layout (Sugiyama-style, top = ancestors) is enough; a true force-directed layout isn't necessary and would fight against genealogical readability anyway.

**Navigation:** tapping any node re-centers the graph on that person (same recursive query, new root) and pushes it as a navigation entry so back/forward works; tapping a `proper_noun_references` chip jumps straight into the Bible reading screen at that verse.

---

## Cross-cutting notes

- **Accessibility:** every feature above that relies on color (Speaker Highlighting, Translation Transparency markers, Family Tree Map generation bands) needs a non-color-dependent fallback (label, pattern, or shape) — bake this into each component's design, not as a later pass.
- **Offline-first:** all STEP-derived tables are static and bundled; none of these features requires network access. Only iCloud sync (user data) and any future "check for dataset updates" mechanism touch the network.
- **Reuse over duplication:** §1/§4 share one popover component; §9/§10 share one verse-row layout; §7's rendering reuses the existing `ArticleBlock` highlight pipeline from `text-editor-kit`. Building these as one component each, parameterized by data source, is what keeps the single-codebase promise (SwiftUI + Skip Lite) realistic across iOS/macOS/Android.
