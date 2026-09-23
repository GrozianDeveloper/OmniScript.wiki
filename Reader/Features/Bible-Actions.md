Feature recipes. Canonical steps: [Feature recipe](../Database/Feature-Recipe.md). Data: [Library Bible](../../Library/Features/Bible.md).

Plain step first. Column names under it.

Open a chapter





Reader picks a book and chapter.



Load verse rows for that chapter from core.



Load the sentence text from the open translation file, matched by verse id.



If they turned on interlinear, load original words for those verse ids, then glosses from the UI file.

Columns: books.id → verses.book_id + verses.chapter → tr.verses.verse_id + tr.verses.text. Interlinear adds original_words.verse_id, word_index, surface_text, then ui.word_glosses.gloss.

Switch Bible edition





Detach the current tr- file.



Attach the new one.



Read the same verse ids. Book and chapter position stay put.

Columns: tr.meta.code, tr.meta.language, tr.meta.method_scale (picker dot), tr.meta.short_description (line under the name), tr.verses.text.

Switch interface language





Detach ui-en (or whichever is open).



Attach ui-uk (or the chosen language).



Core words and the Bible edition stay. Book names, glosses, lexicon paragraphs, grammar sentences, and people descriptions change.

Columns: ui.book_names.name, ui.word_glosses.gloss, ui.lexicon_text, ui.morph_text, ui.proper_noun_text, ui.name_text.

Tap a word





Find the original word by verse id + position in the verse.



Load its pieces (Hebrew often has prefix + root + suffix; Greek is usually one piece).



For each piece, load the dictionary row and the grammar code from core.



Load the gloss, definition, and plain-language grammar from the UI file.



If the dictionary number is also a person or place, offer the name screen.

Columns in order: original_words.verse_id, original_words.word_index → original_word_morphemes.morpheme_index, lexicon_entry_id, morph_code_id → lexicon_entries.headword, transliteration, d_strong → morph_codes.code + slots → ui.lexicon_text.gloss, definition_html → ui.morph_text.plain_gloss (simple) or plain_label (advanced).

Words added for readability, and edition differences





Interlinear row already has the original word.



Italic or underline when translators supplied a word with no Hebrew/Greek token.



A separate toggle fades words missing from the edition the reader is comparing (Greek NT only).

Columns: original_words.added_for_readability, original_words.editions_bitmask.

Search the open Bible





Search the full-text index inside the open tr- file.



Show hits as verse text, jump with the verse id back to core for book and chapter.

Columns: tr.verses.text (FTS), tr.verses.verse_id, then verses.book_id, chapter, verse.

Search by original meaning





Search lexicon gloss and definition in the UI language.



Collect dictionary ids.



In core, find every morpheme with those ids, then the word, then the verse.



Display the verse from the open translation, and mark the original word.

Columns: ui.lexicon_text.gloss, definition_html → original_word_morphemes.lexicon_entry_id → original_words.verse_id → tr.verses.text.

This finds ἀγάπη whether the open Bible says "love", "charity", or "любовь".

Bible shortcut





Parse a reference (Jhn 3:16, 1Co 13, Gen.1.1).



Map the book token to [books.abbreviation](./core.md#books-abbreviation) (STEP code) or [ui_book_names.abbreviation](./ui-{iso}.md#ui_book_names-abbreviation) when the label is translated.



Build verse_id and open that row.

Columns: [abbreviation](./core.md#books-abbreviation) → [id](./core.md#books-id) → [verses.id](./core.md#verses-id).

Compare two editions when verse numbers differ





Both columns share the standard verse id.



Look up rows whose standard verse is this id and whose source_type matches the other edition's tradition.



keep — same number. renumber — show the other number as a badge. merge or concatenation — one column spans several verse rows.



Run tests only when that cell is filled.

Columns: tr.meta.versification_tradition → versification_mappings.source_type, standard_verse_id, source_verse_id, action, tests → ui.versification_text for the footnote sentence.

Name and family





From the tapped word's d_strong / u_strong, find the person.



Confirm with the verse id, so three different Herods stay three people.



Show the short line, then longer writeups, from the UI file.



Family map walks proper_noun_relations up and down. Filter by book uses proper_noun_references → verses.

Columns: lexicon_entries.u_strong → proper_nouns.u_strong → proper_noun_names → proper_noun_references.verse_id → ui.proper_noun_text.briefest … article → proper_noun_relations.relation_type.