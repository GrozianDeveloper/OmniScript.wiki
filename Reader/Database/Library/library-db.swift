// Example rows. Types live in core.swift, tr-{code}.swift, and ui-{iso}.swift.

/// Gen 1:1, one edition (`SMP`), one interface (`en`).
/// Ids are the joins. `1:2` exists so versification has a second verse. Adam exists so the family edge has two ends.
enum LibraryExample {
    // core.sqlite

    static let genesis = Book(id: 1, abbreviation: "Gen", section: .ot, original_corpus: .hebrew, chapter_count: 50)

    /// `1 * 10000000 + 1 * 10000 + 1 * 10 + 0`
    static let gen1_1 = Verse(id: 10010010, book_id: genesis.id, chapter: 1, verse: 1, subverse: 0)
    /// Other numbering of the same line. `1 * 10000000 + 1 * 10000 + 2 * 10 + 0`
    static let gen1_2 = Verse(id: 10010020, book_id: genesis.id, chapter: 1, verse: 2, subverse: 0)

    static let noun = MorphCode(id: 1, language: .hebrew, code: "Ncmsa", function: "noun", tense_stem: "", voice: "", mood_form: "", person: "", number: "sg", gender: "m")
    static let verb = MorphCode(id: 2, language: .hebrew, code: "Vqp3ms", function: "verb", tense_stem: "qal", voice: "active", mood_form: "perfect", person: "3", number: "sg", gender: "m")
    static let prefix = MorphCode(id: 3, language: .hebrew, code: "H:P", function: "prefix", tense_stem: "", voice: "", mood_form: "", person: "", number: "", gender: "")

    static let inPrefix = LexiconEntry(id: 1, language: .hebrew, e_strong: "H9003", d_strong: "H9003", u_strong: "", parent_id: nil, headword: "בְּ", transliteration: "be", brief_morph_code_id: prefix.id)
    static let beginning = LexiconEntry(id: 2, language: .hebrew, e_strong: "H7225", d_strong: "H7225", u_strong: "", parent_id: nil, headword: "רֵאשִׁית", transliteration: "reshit", brief_morph_code_id: noun.id)
    static let create = LexiconEntry(id: 3, language: .hebrew, e_strong: "H1254", d_strong: "H1254A", u_strong: "", parent_id: nil, headword: "בָּרָא", transliteration: "bara", brief_morph_code_id: verb.id)
    /// Second sense. `parent_id` points at `create`.
    static let createShape = LexiconEntry(id: 4, language: .hebrew, e_strong: "H1254", d_strong: "H1254B", u_strong: "", parent_id: create.id, headword: "בָּרָא", transliteration: "bara", brief_morph_code_id: verb.id)
    /// `u_strong` matches `god.u_strong`.
    static let godLexicon = LexiconEntry(id: 5, language: .hebrew, e_strong: "H0430", d_strong: "H0430G", u_strong: "H0430", parent_id: nil, headword: "אֱלֹהִים", transliteration: "elohim", brief_morph_code_id: noun.id)

    static let wordBeginning = OriginalWord(id: 1, verse_id: gen1_1.id, word_index: 1, language: .hebrew, surface_text: "בְּרֵאשִׁית", transliteration: "bereshit", editions_bitmask: 0, added_for_readability: 0, conjoin_word_index: 0)
    static let wordCreated = OriginalWord(id: 2, verse_id: gen1_1.id, word_index: 2, language: .hebrew, surface_text: "בָּרָא", transliteration: "bara", editions_bitmask: 0, added_for_readability: 0, conjoin_word_index: 0)
    static let wordGod = OriginalWord(id: 3, verse_id: gen1_1.id, word_index: 3, language: .hebrew, surface_text: "אֱלֹהִים", transliteration: "elohim", editions_bitmask: 0, added_for_readability: 0, conjoin_word_index: 0)

    /// Prefix + root of בְּרֵאשִׁית. The verb and the name are one piece each.
    static let morphBeginningPrefix = OriginalWordMorpheme(id: 1, word_id: wordBeginning.id, morpheme_index: 0, lexicon_entry_id: inPrefix.id, morph_code_id: prefix.id)
    static let morphBeginningRoot = OriginalWordMorpheme(id: 2, word_id: wordBeginning.id, morpheme_index: 1, lexicon_entry_id: beginning.id, morph_code_id: noun.id)
    static let morphCreated = OriginalWordMorpheme(id: 3, word_id: wordCreated.id, morpheme_index: 1, lexicon_entry_id: create.id, morph_code_id: verb.id)
    static let morphGod = OriginalWordMorpheme(id: 4, word_id: wordGod.id, morpheme_index: 1, lexicon_entry_id: godLexicon.id, morph_code_id: noun.id)

    static let God = ProperNoun(id: 1, category: .person, unified_name: "God", u_strong: "H0430")
    static let adam = ProperNoun(id: 2, category: .person, unified_name: "Adam", u_strong: "H0121")

    static let nameGod = ProperNounName(id: 1, proper_noun_id: God.id, significance: .named, unique_name: "God@Gen.1.1", d_strong: "H0430G", e_strong: "H0430", original_text: "אֱלֹהִים")
    static let nameAdam = ProperNounName(id: 2, proper_noun_id: adam.id, significance: .named, unique_name: "Adam@Gen.2.7", d_strong: "H0121G", e_strong: "H0120", original_text: "אָדָם")

    /// Elohim occurs once in Gen 1:1.
    static let godInGen1_1 = ProperNounReference(id: 1, proper_noun_name_id: nameGod.id, verse_id: gen1_1.id, occurrence: 0)
    /// Adam's header lists God as father. Walk up: Adam → God. God is the person in the verse.
    static let adamFather = ProperNounRelation(id: 1, proper_noun_id: adam.id, related_proper_noun_id: god.id, relation_type: .parentMale, qualifier: nil)

    /// Edition `SMP` uses tradition `Heb`, so this rule applies to Gen 1:1.
    static let hebNumbers = VersificationMapping(id: 1, source_type: "Heb", source_verse_id: gen1_2.id, standard_verse_id: gen1_1.id, action: .renumber, note_class: .necessary, note_marker: "(2)", tests: "")

    // tr-SMP.sqlite

    static let sampleEdition = TranslationMeta(code: "SMP", language: "en", name: "Sample", method_scale: 20, short_description: "Word for word", versification_tradition: "Heb", license_note: "")
    static let sampleGen1_1 = TranslationVerse(verse_id: gen1_1.id, text: "In the beginning God created")
    static let sampleGen1_2 = TranslationVerse(verse_id: gen1_2.id, text: "In the beginning God created")

    // ui-en.sqlite

    static let english = InterfaceMeta(language: "en")
    static let genesisName = BookName(book_id: genesis.id, name: "Genesis", abbreviation: "Gen")

    static let glossBeginning = WordGloss(word_id: wordBeginning.id, gloss: "in beginning")
    static let glossCreated = WordGloss(word_id: wordCreated.id, gloss: "created")
    static let glossGod = WordGloss(word_id: wordGod.id, gloss: "God")

    static let textIn = LexiconText(lexicon_entry_id: inPrefix.id, gloss: "in", definition_html: "<p>in, with</p>")
    static let textBeginning = LexiconText(lexicon_entry_id: beginning.id, gloss: "beginning", definition_html: "<p>first, beginning</p>")
    static let textCreate = LexiconText(lexicon_entry_id: create.id, gloss: "create", definition_html: "<p>shape, create</p>")
    static let textCreateShape = LexiconText(lexicon_entry_id: createShape.id, gloss: "form", definition_html: "<p>form, as a craftsman</p>")
    static let textGod = LexiconText(lexicon_entry_id: godLexicon.id, gloss: "God", definition_html: "<p>God</p>")

    static let textNoun = MorphText(morph_code_id: noun.id, plain_label: "noun, masculine singular", plain_gloss: "a masculine singular noun")
    static let textVerb = MorphText(morph_code_id: verb.id, plain_label: "verb, qal, perfect, third person, masculine singular", plain_gloss: "he did it")
    static let textPrefix = MorphText(morph_code_id: prefix.id, plain_label: "prefix", plain_gloss: "a prefix on the next word")

    static let aboutGod = ProperNounText(proper_noun_id: god.id, description: "Creator", tribe_nation: "", summary_html: "God creates.", type_label: "God", briefest: "God", brief: "The creator.", short: "God, who creates in Genesis 1.", article: "God creates the heavens and the earth.")
    static let aboutAdam = ProperNounText(proper_noun_id: adam.id, description: "First man", tribe_nation: "", summary_html: "Adam is the first man.", type_label: "man", briefest: "Adam", brief: "The first man.", short: "Adam, the first man.", article: "Adam is formed from the ground.")

    static let labelGod = NameText(proper_noun_name_id: nameGod.id, translated_name: "God")
    static let labelAdam = NameText(proper_noun_name_id: nameAdam.id, translated_name: "Adam")

    static let hebNote = VersificationText(mapping_id: hebNumbers.id, reversification_note: "Numbered %1:2% in this edition.", versification_note: "1:2", ancient_versions: "Hebrew=1:1")
}
