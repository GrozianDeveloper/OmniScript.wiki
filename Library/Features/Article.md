# Article
Feature reach text container

Contents:


## Features
For showing content, uses: [TextView](../../Kits/index.md)

- Article section versions: Article can have different versions of the section (eg for Catlic, Baptist, Presbyterian...) 
*(user can easily switch & read them side by side)*
- Formatting:
    - Font
        - With support to Dynamic Typing (auto-sizing)
    - Color
        - With support to theme changes (switching dark ↔ light mode)
- Spelling and Grammar
- Dictation
- Videos, Images, Maps, Custom Views
- Difficult / custom content layouts

## Editing UX

Very easy, supports commands and more read in TextView

## ID

| Kind | Pattern | English Example | Ru Example |
| --- | --- | --- | --- |
| `book` | `{lang}{Book.ID}{code}` | `1kjv` | `ru1kjv` - Genesis |
| `chapter` | `{lang}{Book.ID}{code}{chapter.ID}` | `1kjv1` | `ru1kjv1` — Genesis 1 |
| `verse` | `{lang}{Verse.ID}{code}` | `10010010kjv` | `ru10010010kjv` — Gen 1:1. [`verses.id`](../../Reader/Database/core.md#verses-id) + edition [`tr_meta.code`](../../Reader/Database/tr-{code}.md#tr_meta-code) |
| `word` | `{OriginalWord.ID}{lang}` | `2` | `2ru` — בְּרֵאשִׁית in Gen 1:1 |
| `lexicon` | `{LexiconEntry.ID}_{lang}` | `2_` | `2_ru` — רֵאשִׁית |
| `name` | `{lang}{ProperNoun.ID}` | ` 2` | `ru2` — Adam |
| `event` | `{lang}{Event.ID}` | `_1` | `ru_1` - Creation story |
| `edition` | `{lang}_{code}` | `_kjv` | `ru_kjv` - KJV details |

`lang` is the interface language (`en`, `ru`). Present only when non `en`, eg event: `_1` / `ru_1`. The same subject in another language is another article.

`code` is the Bible translation (`kjv`, `rst`), lowercase, same token as `tr-{code}.sqlite`. It is present only when the article is about that edition's text. Hebrew and Greek tokens, dictionary senses, and people stay one article per language.

A section version (Catholic, Baptist, Presbyterian) is not part of this id. Same id, another version, read side by side.