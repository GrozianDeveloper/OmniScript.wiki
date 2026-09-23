# Mobile databases (SQLite, on-device)

Related documentation:
- [Library Database](../../Library/Database/Readme.md): Library Backend Databases
- [Local Databases Managment](Library/managment.md): Life-cycle, install, manage translations
- [Local Library Database](Library/library-db.md): How localy Library stored
    - [Sample rows](Library/library-db.swift): Library example (how each files connect)
    - [core.sqlite](Library/core.md): books, verses, originals, lexicon, names. Types: [core.swift](Library/core.swift)
    - [tr-{code}.sqlite](Library/tr-{code}.md): one Bible edition. Types: [tr-{code}.swift](Library/tr-{code}.swift)
    - [ui-{iso}.sqlite](Library/ui-{iso}.md): one interface language. Types: [ui-{iso}.swift](Library/ui-{iso}.swift)
- [User Database](User/user-db.md): Main user's database - all related to the user