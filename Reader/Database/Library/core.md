## `core.sqlite`

### books

Shelf order and the STEP abbreviation for every writing.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="books-id"></a>`id` | Shelf number. Order is the catalog below. | INTEGER PRIMARY KEY. Referenced by verses.book_id and ui_book_names.book_id. |  | Book picker, shortcuts, verse id. |
| <a id="books-abbreviation"></a>`abbreviation` | STEP reference code. OT and NT are the first three letters, except Jdg, Sng, Ezk, Jol, Nam, Mrk, Jhn, Php, Phm, Jas, 1Jn, 2Jn, 3Jn. Apocrypha and alternate manuscripts use their own STEP codes. | TEXT NOT NULL UNIQUE. |  | Shortcuts and import. The picker shows this until a UI file supplies a local short label. |
| <a id="books-section"></a>`section` | Which part of the shelf this writing is. | INTEGER NOT NULL. 0 = ot, 1 = apoc, 2 = alt, 3 = nt. |  | Picker filters. |
| <a id="books-original_corpus"></a>`original_corpus` | Whether core contains original-language tokens for this book. | INTEGER NOT NULL. 0 = hebrew (TAHOT), 1 = greek (TAGNT), 2 = none yet. A translation file may still have the verse text. |  | Interlinear hides itself when this is 2. |
| <a id="books-chapter_count"></a>`chapter_count` | How many chapters the scroller offers. | INTEGER NOT NULL. Highest verses.chapter, written at build. |  | Chapter picker and next-chapter bounds. |

Section: `0` ot, `1` apoc, `2` alt, `3` nt. Original corpus: `0` hebrew, `1` greek, `2` none yet.

### verses

One standard (KJV/NRSV) verse. Every edition, original word, and name hit uses this id.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="verses-id"></a>`id` | Universal verse number. | INTEGER PRIMARY KEY. book_id * 10000000 + chapter * 10000 + verse * 10 + subverse. Same value in tr_verses.verse_id. |  | Join key for text, original words, names, and versification. |
| <a id="verses-book_id"></a>`book_id` | Which writing. | INTEGER NOT NULL → books.id. |  | Title after a search hit or a shortcut. |
| <a id="verses-chapter"></a>`chapter` | Chapter inside the book. | INTEGER NOT NULL, 1-based. |  | Load a chapter: book_id + chapter. |
| <a id="verses-verse"></a>`verse` | Verse inside the chapter. | INTEGER NOT NULL, 1-based. |  | Verse number on the page and in shortcuts. |
| <a id="verses-subverse"></a>`subverse` | Split inside one verse number. Most verses are whole. | INTEGER NOT NULL. 0 = whole, 1 = a, 2 = b. |  | Show 25b only when this is not 0. |

Check values:

| Verse | id |
| --- | --- |
| Gen 1:1 | `10010010` |
| Gen 2:25b | `10020252` |
| Psa 119:176 | `191191760` |
| Jhn 3:16 | `690030160` |

Book 92 still fits in a 32-bit integer. Psalm 119 has 176 verses, so `verse * 10` stays under `10000`.

### original_words

One Hebrew, Aramaic, or Greek token. The gloss in the reader's language is ui_word_glosses, not a column here.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="original_words-id"></a>`id` | This token's number. | INTEGER PRIMARY KEY. Stable across builds, assigned in (verse_id, word_index) order, so a UI gloss file keeps matching. |  | ui_word_glosses.word_id and the morpheme parent. |
| <a id="original_words-verse_id"></a>`verse_id` | Standard verse this token sits in. | INTEGER NOT NULL → verses.id. Unique with word_index. |  | Interlinear for the open chapter. Jump from a word back to the verse. |
| <a id="original_words-word_index"></a>`word_index` | Position in the verse, starting at 1. Matches STEP #01, #02. | INTEGER NOT NULL. |  | Tap target. Chip order left to right. |
| <a id="original_words-language"></a>`language` | Which original language this token is. | INTEGER NOT NULL. 0 = Hebrew, 1 = Greek, 2 = Aramaic (still in this table). |  | Font and direction. Hebrew vs Greek lexicon. |
| <a id="original_words-surface_text"></a>`surface_text` | The word as written, with vowels or accents. | TEXT NOT NULL. TAGNT Greek, or the pointed Hebrew half of TAHOT column 2. | בְּרֵאשִׁ֖ית | Interlinear original line. Does not change with interface language. |
| <a id="original_words-transliteration"></a>`transliteration` | The same word in Latin letters. | TEXT NOT NULL. One form per build (TAHOT syllables may keep dots). | bereshit | Line under the headword in the word popover. |
| <a id="original_words-editions_bitmask"></a>`editions_bitmask` | Which printed Greek New Testaments include this exact word. Hebrew stays 0 (one Leningrad text). | INTEGER NOT NULL. Bits: 1 NA28, 2 NA27, 4 Tyndale, 8 SBL, 16 WH, 32 Tregelles, 64 TR, 128 Byz. | 255 = all eight. 0 = Hebrew. | Transparency toggle. Fade the word when the chosen edition's bit is off. |
| <a id="original_words-added_for_readability"></a>`added_for_readability` | Translators supplied a word the original sentence does not have. | INTEGER NOT NULL. 0 = the token exists in Hebrew or Greek. 1 = placeholder so the columns still line up. |  | Italic or underline. Separate switch from the edition bitmask. |
| <a id="original_words-conjoin_word_index"></a>`conjoin_word_index` | Several tokens share one meaning. 0 means this token's gloss is its own. | INTEGER NOT NULL. When not 0, the word_index of the group's first token in this verse. Members share the anchor's UI gloss. |  | One gloss under an idiom. |

### original_word_morphemes

Pieces of one token. Hebrew is often prefix + root + suffix. Greek is usually one row.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="original_word_morphemes-id"></a>`id` | This piece's number. | INTEGER PRIMARY KEY. |  | Popover chip. |
| <a id="original_word_morphemes-word_id"></a>`word_id` | The whole token. | INTEGER NOT NULL → original_words.id. Unique with morpheme_index. |  | Load chips for the tapped word. |
| <a id="original_word_morphemes-morpheme_index"></a>`morpheme_index` | Order of pieces inside the word. | INTEGER NOT NULL, 0-based. 0 prefix or the only piece, then root, then suffix. |  | Chip order. |
| <a id="original_word_morphemes-lexicon_entry_id"></a>`lexicon_entry_id` | Which dictionary sense this piece is. | INTEGER NOT NULL → lexicon_entries.id. Indexed for meaning search. |  | Word details, meaning search, name detection. |
| <a id="original_word_morphemes-morph_code_id"></a>`morph_code_id` | Grammar parse of this piece. | INTEGER NOT NULL → morph_codes.id. |  | Grammar block of the popover. |

### lexicon_entries

Dictionary identity from TBESG and TBESH. The paragraph the reader sees is ui_lexicon_text.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="lexicon_entries-id"></a>`id` | One sense of one word. | INTEGER PRIMARY KEY. Screens store this, not a bare Strong number. |  | Popover, lexicon browser, search. |
| <a id="lexicon_entries-language"></a>`language` | Hebrew dictionary or Greek dictionary. | INTEGER NOT NULL. 0 = Hebrew, 1 = Greek. Aramaic tokens still point at Hebrew lexicon rows. |  | Lexicon browser tabs. |
| <a id="lexicon_entries-e_strong"></a>`e_strong` | Extended Strong number shared by every sense of that headword. | TEXT NOT NULL. Indexed, not unique. Several rows may share one e_strong. | G0026 | Group header in the lexicon browser. |
| <a id="lexicon_entries-d_strong"></a>`d_strong` | Same headword, split when the person or the meaning differs. | TEXT NOT NULL UNIQUE. Letter suffix is the split. | G2264H | Join to proper_noun_names.d_strong so the tap hits the right person. |
| <a id="lexicon_entries-u_strong"></a>`u_strong` | One number for one person across every spelling, or the same as d_strong for an ordinary word. | TEXT NOT NULL. Indexed. |  | Name screen. Family graph joins on this, not on the English name. |
| <a id="lexicon_entries-parent_id"></a>`parent_id` | Set when this row is another meaning of a main entry. | INTEGER NULL → lexicon_entries.id. Empty on the main entry. |  | Lexicon browser nests senses under the parent. |
| <a id="lexicon_entries-headword"></a>`headword` | Dictionary form in Hebrew or Greek letters. | TEXT NOT NULL. | ἀγάπη | Popover title. Stays when the interface language changes. |
| <a id="lexicon_entries-transliteration"></a>`transliteration` | Dictionary form in Latin letters. | TEXT NOT NULL. | agapē | Popover subtitle. |
| <a id="lexicon_entries-brief_morph_code_id"></a>`brief_morph_code_id` | Short grammar tag from the lexicon, not the full parse of one verse. | INTEGER NULL → morph_codes.id. Empty only when the source row has no grammar tag. |  | Small grammar chip on the lexicon row. |

### morph_codes

Each grammar code once. Slots are stable tokens. Sentences live in ui_morph_text.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="morph_codes-id"></a>`id` | This parse's number. | INTEGER PRIMARY KEY. |  | Morphemes, lexicon, and ui_morph_text point here. |
| <a id="morph_codes-language"></a>`language` | Hebrew code system or Greek code system. | INTEGER NOT NULL. Unique with code. 0 = Hebrew or Aramaic, 1 = Greek. |  | Do not mix two codes that look alike. |
| <a id="morph_codes-code"></a>`code` | Raw abbreviation. | TEXT NOT NULL. Full parses (V-AAI-3S, Ncfsa) and brief lexicon tags (G:N-F, H:V) share this table. | V-AAI-3S | Advanced popover. The line the reader can tap. |
| <a id="morph_codes-function"></a>`function` | Job of the word. | TEXT NOT NULL token: verb, noun, art, adj, adv, pron, prep, conj, prt, num, prefix, suffix, name, other. |  | One segment of the parse legend. The UI file translates the token. |
| <a id="morph_codes-tense_stem"></a>`tense_stem` | Greek tense, or Hebrew stem. Empty when that part of speech has none. | TEXT NOT NULL. Empty string if none. |  | Legend segment. |
| <a id="morph_codes-voice"></a>`voice` | Who does the action. Empty if the code has none. | TEXT NOT NULL. Empty string if none. |  | Legend segment. |
| <a id="morph_codes-mood_form"></a>`mood_form` | Greek mood, or Hebrew form (perfect, imperfect). Empty if none. | TEXT NOT NULL. Empty string if none. |  | Legend segment. |
| <a id="morph_codes-person"></a>`person` | First, second, or third person. Empty for nouns. | TEXT NOT NULL. 1, 2, 3, or empty. |  | Legend segment. |
| <a id="morph_codes-number"></a>`number` | One, or more than one. | TEXT NOT NULL. sg, pl, or empty. |  | Legend segment. |
| <a id="morph_codes-gender"></a>`gender` | Masculine, feminine, or common. Empty when the code does not mark it. | TEXT NOT NULL. m, f, c, or empty. |  | Legend segment. Hidden when empty. |

### proper_nouns

One person, place, or other named thing (TIPNR). Sentences about them are ui_proper_noun_text.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="proper_nouns-id"></a>`id` | This person or place inside the app. | INTEGER PRIMARY KEY. |  | Family-map node. UI text key. |
| <a id="proper_nouns-category"></a>`category` | Person, place, both, or other. | TEXT NOT NULL. person, place, place_person, other. |  | Icon. The family map shows people unless the filter asks for places. |
| <a id="proper_nouns-unified_name"></a>`unified_name` | STEP's label for this individual, used at import. Not the name on screen. | TEXT NOT NULL. Form Name@FirstRef, without the Strong suffix. | Moses@Exo.2.1 | Import identity. The screen title comes from the UI file. |
| <a id="proper_nouns-u_strong"></a>`u_strong` | Unified Strong number shared with the lexicon. | TEXT NOT NULL. Indexed. Joins to lexicon_entries.u_strong. |  | From a tapped word, find the person without matching English spelling. |

### proper_noun_names

Every spelling of that person. Simon, Peter, and Cephas are three rows under one proper_noun_id.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="proper_noun_names-id"></a>`id` | This spelling's number. | INTEGER PRIMARY KEY. |  | ui_name_text and reference rows. |
| <a id="proper_noun_names-proper_noun_id"></a>`proper_noun_id` | Who this spelling belongs to. | INTEGER NOT NULL → proper_nouns.id. |  | Every verse for this person is the union of all spellings. |
| <a id="proper_noun_names-significance"></a>`significance` | The individual, or the group called by that name. | TEXT NOT NULL. named, or group. |  | Name screen can mark a collective use. |
| <a id="proper_noun_names-unique_name"></a>`unique_name` | STEP disambiguator, usually the name plus a verse. | TEXT NOT NULL. | Herod@Mat.14.1 | Import and debug. Not the title. |
| <a id="proper_noun_names-d_strong"></a>`d_strong` | Disambiguated Strong number for this spelling. | TEXT NOT NULL. Indexed. |  | Match the tapped morpheme's d_strong plus the current verse. |
| <a id="proper_noun_names-e_strong"></a>`e_strong` | Extended Strong number before the person-letter split. | TEXT NOT NULL. |  | Lexicon cross-link. |
| <a id="proper_noun_names-original_text"></a>`original_text` | How this name is spelled in Hebrew or Greek. | TEXT NOT NULL. | מֹשֶׁה | Original line on the name screen. The translated label is ui_name_text. |

### proper_noun_references

One row each time that spelling occurs in a verse.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="proper_noun_references-id"></a>`id` | This occurrence. | INTEGER PRIMARY KEY. |  | Verse list on the name screen. |
| <a id="proper_noun_references-proper_noun_name_id"></a>`proper_noun_name_id` | Which spelling occurred. | INTEGER NOT NULL → proper_noun_names.id. |  | One spelling, or join up to the person for every spelling. |
| <a id="proper_noun_references-verse_id"></a>`verse_id` | Standard verse of the hit. | INTEGER NOT NULL → verses.id. |  | Open that verse. Family-map book filter joins here. |
| <a id="proper_noun_references-occurrence"></a>`occurrence` | Which hit, when the same spelling appears twice in one verse. | INTEGER NOT NULL. 0 = the only hit, 1 = first (a), 2 = second (b). |  | Highlight the right token. |

### proper_noun_relations

One family link. This is the family map.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="proper_noun_relations-id"></a>`id` | This link. | INTEGER PRIMARY KEY. |  | Edge while laying out the map. |
| <a id="proper_noun_relations-proper_noun_id"></a>`proper_noun_id` | The person this link starts from. | INTEGER NOT NULL → proper_nouns.id. Each TIPNR fact is stored once, in the direction of that source column. |  | Walk down to offspring and sideways to siblings. |
| <a id="proper_noun_relations-related_proper_noun_id"></a>`related_proper_noun_id` | The other person. | INTEGER NOT NULL → proper_nouns.id. Indexed so walking up is as fast as walking down. |  | Walk up to parents. A recursive query uses both columns. |
| <a id="proper_noun_relations-relation_type"></a>`relation_type` | How the two are related. | TEXT NOT NULL. parent_male, parent_female, sibling, partner, offspring. |  | Map layout. A branch filter keeps offspring and sibling. |
| <a id="proper_noun_relations-qualifier"></a>`qualifier` | Extra precision when parent is not a direct parent. | TEXT NOT NULL. Empty, descended, ancestor, or founder. TIPNR (d), (a), (f). |  | The map can label ancestor instead of father. |

### versification_mappings

How another numbering lines up with the standard verse. Footnote sentences are ui_versification_text. No row means the numbers already match.

| Attribute | Description | Technical | Example | Use |
| --- | --- | --- | --- | --- |
| <a id="versification_mappings-id"></a>`id` | This alignment rule. | INTEGER PRIMARY KEY. |  | ui_versification_text.mapping_id. |
| <a id="versification_mappings-source_type"></a>`source_type` | Which numbering tradition this row describes. | TEXT NOT NULL. Must match tr_meta.versification_tradition. Indexed with standard_verse_id. | Greek2 | Comparison loads only that edition's tradition. |
| <a id="versification_mappings-source_verse_id"></a>`source_verse_id` | The verse id under that tradition's numbers. | INTEGER NOT NULL → verses.id. The id formula uses the source book, chapter, and verse, so the other number is a real verse row. |  | Which block to pull from the other edition. |
| <a id="versification_mappings-standard_verse_id"></a>`standard_verse_id` | The KJV/NRSV verse this rule hangs on. | INTEGER NOT NULL → verses.id. |  | Lock comparison columns together. |
| <a id="versification_mappings-action"></a>`action` | What to do when showing the other edition. | TEXT NOT NULL. keep, renumber, merge, concatenation. |  | keep = same verse. renumber = a badge. merge and concatenation = one column spans several rows. |
| <a id="versification_mappings-note_class"></a>`note_class` | How important the footnote is. | TEXT NOT NULL. necessary, optional, academic. |  | Footnote filter. |
| <a id="versification_mappings-note_marker"></a>`note_marker` | The marker drawn next to the verse number. | TEXT NOT NULL. Empty if TVTMS has no marker. The sentence is not in this column. |  | Badge glyph. |
| <a id="versification_mappings-tests"></a>`tests` | Apply this rule only when the open Bible's chapter shape matches. | TEXT NOT NULL. Empty for a normal lookup. A small evaluator runs only when this is filled. | Gen.2:25=Exist & Gen.2:24=Last | Rare path of the versification engine. |



| ID | Abbreviation | Name | section | original_corpus |
| --- | --- | --- | --- | --- |
| 1 | Gen | Genesis | 0 | 0 |
| 2 | Exo | Exodus | 0 | 0 |
| 3 | Lev | Leviticus | 0 | 0 |
| 4 | Num | Numbers | 0 | 0 |
| 5 | Deu | Deuteronomy | 0 | 0 |
| 6 | Jos | Joshua | 0 | 0 |
| 7 | Jdg | Judges | 0 | 0 |
| 8 | Rut | Ruth | 0 | 0 |
| 9 | 1Sa | 1 Samuel | 0 | 0 |
| 10 | 2Sa | 2 Samuel | 0 | 0 |
| 11 | 1Ki | 1 Kings | 0 | 0 |
| 12 | 2Ki | 2 Kings | 0 | 0 |
| 13 | 1Ch | 1 Chronicles | 0 | 0 |
| 14 | 2Ch | 2 Chronicles | 0 | 0 |
| 15 | Ezr | Ezra | 0 | 0 |
| 16 | Neh | Nehemiah | 0 | 0 |
| 17 | Est | Esther | 0 | 0 |
| 18 | Job | Job | 0 | 0 |
| 19 | Psa | Psalms | 0 | 0 |
| 20 | Pro | Proverbs | 0 | 0 |
| 21 | Ecc | Ecclesiastes | 0 | 0 |
| 22 | Sng | Song of Songs | 0 | 0 |
| 23 | Isa | Isaiah | 0 | 0 |
| 24 | Jer | Jeremiah | 0 | 0 |
| 25 | Lam | Lamentations | 0 | 0 |
| 26 | Ezk | Ezekiel | 0 | 0 |
| 27 | Dan | Daniel | 0 | 0 |
| 28 | Hos | Hosea | 0 | 0 |
| 29 | Jol | Joel | 0 | 0 |
| 30 | Amo | Amos | 0 | 0 |
| 31 | Oba | Obadiah | 0 | 0 |
| 32 | Jon | Jonah | 0 | 0 |
| 33 | Mic | Micah | 0 | 0 |
| 34 | Nam | Nahum | 0 | 0 |
| 35 | Hab | Habakkuk | 0 | 0 |
| 36 | Zep | Zephaniah | 0 | 0 |
| 37 | Hag | Haggai | 0 | 0 |
| 38 | Zec | Zechariah | 0 | 0 |
| 39 | Mal | Malachi | 0 | 0 |
| 40 | Tob | Tobit | 1 | 2 |
| 41 | Jdt | Judith | 1 | 2 |
| 42 | EsG | Esther (Greek) | 1 | 2 |
| 43 | Wis | Wisdom of Solomon | 1 | 2 |
| 44 | Sir | Sirach | 1 | 2 |
| 45 | Bar | Baruch | 1 | 2 |
| 46 | LJe | Letter of Jeremiah | 1 | 2 |
| 47 | S3Y | Song of the Three | 1 | 2 |
| 48 | Sus | Susanna | 1 | 2 |
| 49 | Bel | Bel and the Dragon | 1 | 2 |
| 50 | 1Ma | 1 Maccabees | 1 | 2 |
| 51 | 2Ma | 2 Maccabees | 1 | 2 |
| 52 | 3Ma | 3 Maccabees | 1 | 2 |
| 53 | 4Ma | 4 Maccabees | 1 | 2 |
| 54 | 1Es | 1 Esdras | 1 | 2 |
| 55 | 2Es | 2 Esdras | 1 | 2 |
| 56 | Man | Prayer of Manasseh | 1 | 2 |
| 57 | Ps2 | Psalm 151 | 1 | 2 |
| 58 | Oda | Odes | 1 | 2 |
| 59 | PsS | Psalms of Solomon | 1 | 2 |
| 60 | JsA | Joshua (alternate) | 2 | 2 |
| 61 | JdB | Judges (alternate) | 2 | 2 |
| 62 | TbS | Tobit (Sinaiticus) | 2 | 2 |
| 63 | SsT | Susanna (Theodotion) | 2 | 2 |
| 64 | DnT | Daniel (Theodotion) | 2 | 2 |
| 65 | BlT | Bel (Theodotion) | 2 | 2 |
| 66 | Mat | Matthew | 3 | 1 |
| 67 | Mrk | Mark | 3 | 1 |
| 68 | Luk | Luke | 3 | 1 |
| 69 | Jhn | John | 3 | 1 |
| 70 | Act | Acts | 3 | 1 |
| 71 | Rom | Romans | 3 | 1 |
| 72 | 1Co | 1 Corinthians | 3 | 1 |
| 73 | 2Co | 2 Corinthians | 3 | 1 |
| 74 | Gal | Galatians | 3 | 1 |
| 75 | Eph | Ephesians | 3 | 1 |
| 76 | Php | Philippians | 3 | 1 |
| 77 | Col | Colossians | 3 | 1 |
| 78 | 1Th | 1 Thessalonians | 3 | 1 |
| 79 | 2Th | 2 Thessalonians | 3 | 1 |
| 80 | 1Ti | 1 Timothy | 3 | 1 |
| 81 | 2Ti | 2 Timothy | 3 | 1 |
| 82 | Tit | Titus | 3 | 1 |
| 83 | Phm | Philemon | 3 | 1 |
| 84 | Heb | Hebrews | 3 | 1 |
| 85 | Jas | James | 3 | 1 |
| 86 | 1Pe | 1 Peter | 3 | 1 |
| 87 | 2Pe | 2 Peter | 3 | 1 |
| 88 | 1Jn | 1 John | 3 | 1 |
| 89 | 2Jn | 2 John | 3 | 1 |
| 90 | 3Jn | 3 John | 3 | 1 |
| 91 | Jud | Jude | 3 | 1 |
| 92 | Rev | Revelation | 3 | 1 |