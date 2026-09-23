- Data: [Library Bible](../../Library/Features/Bible.md). Steps: [Feature recipe](../Database/Feature-Recipe.md). Edition file: [translation](../../Library/Database/translation.md)
- [TextView](../../Kits/index.md): For showing & interacting with a Bible

# Selection

Coplex selection behavior, for best UX

Selection Behavior:
- Tap on verse number = select whole verse
- Tap on word = select word (if previous were no selections) 
- Selection brackets can be moved freely
- When user pause selecting (has selected text, but paused selecting more) → show [EditMenu](#editmenu)
- Apple pancil supported

## EditMenu 

EditMenu = Shows suggested actions based on selected text
shows multiple actions at ones, based on criteria (TextViewPlugin)
eg when verse selected, suggested action - compare verses, word selected - see word details

## Word details: Popover to show Word breakdown
Tap on word to reveal is core meaning, root word, morphological...

- [ ] **Name standardization**: Track name variation of singular person / entity across whole Bible *(For Articles)*.
  - `TIPNR`: Maps cross-identities, metadata, and standardized keys for every proper noun in the Bible.
- [ ] **Modernized Lexicon** *(Replacing Flat Strong's)*: Core meaning, root word, translation frequency, and an academic dictionary definition
  - `TBESH` & `TBESG`: High-tier vocabulary definitions for the Old & New Testaments.
- [ ] **Deep Morphological Breakdown**: exact grammatical structure of Greek or Hebrew word
*(e.g: Verb, Aorist, Active, Indicative, 3rd Person Singular or Noun, Dative, Plural, Feminine)*
  - `TAGNT` / `TAHOT`: Parse strings code-mapped to every single word token in the text.
  - `EGMC` & `TEHMC`: Translate cryptic codes (like V-AAI-3S) into  human-readable language (like "Verb, Aorist, Active...")

### Translation selection
- [ ] Under each tranlsatoin, laconicly tell more about it: is it more simplified for reader, for what its best
- [ ] Visual translation method: line which show at the left | **thought-to-thought** *__* **word-to-word** | right
So user could easier select translation to study

### Sophisticated Original Language Semantic Search
Users can search for a semantic concept (e.g., "agape love") across the entire Bible, finding every instance of the Greek root word regardless of how it was translated into English or Russian in specific verses.
- `TBESG` / `TBESH` joined with `TAGNT` / `TAHOT`: Combining the lexicon data tables with the text databases in SQLite allows your app to index searches by Lemma/Root word instantly.

### Text reading:
- [ ] **Speaker Highlighting - Multi-Character**: all speakers have unique colors associated with them
  - This colors will be persistent across whole library
  *(eg God's Words = Red, Moses = Blueish, Peters = Blue)*
- [ ] **Bible Shortcuts (verse references)** — [§7](../../Library/Features/Bible.md#7-bible-shortcuts). Addresses are [`books.abbreviation`](../Database/core.md#books-abbreviation) + [`verses.id`](../Database/core.md#verses-id), not a list inside each translation
- [ ] **Multiple translations**
  - [RST, KJV & Original (Hebrew, Greek)](https://www.crosswire.org/sword/modules/ModDisp.jsp?modType=Bibles)
- [ ] **Translation comparison** — [§9](../../Library/Features/Bible.md#9-verse-numbers-that-differ), [engine](../../Library/Features/Bible.md#versification-engine)
   - [TVTMS](../../Library/STEPData/Readme.md#6-tvtms--translators-versification-traditions-with-methodology-for-standardisation): maps verse numbers across traditions
- [ ] **Highlight words added for readability**: Word-Shedding & Translation Transparency (Interlinear Outlining)
The app displays an interlinear text layout where users can see exactly which Greek/Hebrew words were translated into specific English or Russian phrases, highlighting words that translators added for readability.
  - `TAGNT` / `TAHOT` *(Interlinear/Gloss Columns)*: These datasets include direct, contextual translation glosses mapped directly to the individual lexical root indices.

### Family Tree Map (across whole Bible)
Map of relationships
- [ ] View to navigate across whole map
- [ ] Filter only specific part of the map: 
  - [ ] Family branch. (eg only David's branch)
  - [ ] Shown in specific part of the text: books, chapters, verses. *For "who begat whom" verses*. (eg Luke 3)
  - `TIPNR`: Maps cross-identities, metadata, and standardized keys for every proper noun in the Bible.

## **[Main Source](https://github.com/STEPBible/STEPBible-Data)**
- [ ] *Make sure to *Credit source to "STEP Bible**: [www.STEPBible.org](http://www.stepbible.org/)*

### TAHOT: Translators Amalgamated Hebrew OT
The complete Hebrew Old Testament (Westminster Leningrad Codex base).
- In App: Provides deep morphological parsing. It splits every prefix, root word, and suffix (e.g., "in-the-beginning"). It is the foundational text row for your Old Testament original language view

### TAGNT: Translators Amalgamated Greek NT
The complete Greek New Testament matching the modern critical texts.
- In App: Powers the New Testament original language features, word-by-word structural mappings, and grammatical parsing trees.

### TBESG & TBESH: Translators Brief Lexicon of Extended Strong's for Greek / Hebrew
A deeply corrected, context-sensitive original language dictionary.
- In App: Powers the **"tap on word to see meaning"** view. Unlike 19th-century Strong's mappings which give flat, rigid definitions, this contains modern semantic glosses in both English and Spanish/Russian where translated

### TVTMS: Translators Versification Traditions with Methodology for Standardization
A master table mapping how different Bibles number their chapters and verses.
- In App: Powers translation comparison and multiple translations. (For example: some Russian Bibles or Catholic Bibles number verses slightly differently than the KJV in the Psalms. Without TVTMS, your parallel columns will line up the wrong verses).

### TIPNR: Translators Individualized Proper Names
A specialized dataset tracing every person and place name across the Bible.
- In App: Enhances the "word info" view by instantly mapping connections (e.g., tapping "Aaron" shows a biography note and links to every verse he appears in).