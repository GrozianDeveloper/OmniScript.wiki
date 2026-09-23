# Install

Files from resources: [core](Library/core.md), [ui-en](Library/ui-{iso}.md), and each chosen [edition](Library/tr-{code}.md). Overview: [library](Library/library-db.md). There is no user-content database in this schema.

## Every app start

1. If `core.sqlite` is missing, copy it from the app resources. If the resource is missing, download it.
2. If `ui-en.sqlite` is missing, copy or download it the same way. Other `ui-{iso}.sqlite` files install only when that interface language is chosen.
3. Copy or download each `tr-{code}.sqlite` the reader has selected. Removal is [unselect, then delete](#remove-translation). A selected file that is missing is copied again.
4. After a file is verified, delete the installer copy from temporary storage.
5. Open `core.sqlite` with `PRAGMA query_only = ON`, then attach the active `ui-` file and the active `tr-` file.

```mermaid
flowchart TD
    START[App starts] --> CORE{core.sqlite present?}
    CORE -->|no| CORE_GET[Copy or download core]
    CORE -->|yes| UI{ui-en present?}
    CORE_GET --> UI
    UI -->|no| UI_GET[Copy or download ui-en]
    UI -->|yes| TR{chosen tr- file present?}
    UI_GET --> TR
    TR -->|no| TR_GET[Copy or download that edition]
    TR -->|yes| READY[Attach core, ui, tr]
    TR_GET --> READY
```



Content files are replaced on update. They are never merged with each other.

## Add translation

Install of a packed file. Building that file from verse lines is [Add a translation](../../Library/Features/Bible.md#add-a-translation).

A translation is one [edition file](Library/tr-{code}.md). `core.sqlite` and the open `ui-` file stay as they are. The picker lists files already on disk. Choosing one that is missing installs it.

1. Reader picks a `code` (KJV, RST). The file name is `tr-{code}.sqlite` with the code in lowercase (`tr-kjv.sqlite`).
2. If that file is already in app storage, skip to attach.
3. Copy it from the app resources, or download it into temporary storage.
4. Check the file opens, `meta.code` matches the file name, and `verses_fts` is present. Then move it into app storage and delete the temporary copy.
5. Mark that `code` as selected. Startup recopies a selected edition whose file is missing.
6. `DETACH` the open `tr-` database and `ATTACH` the new file. Book and chapter stay. Read `verses` by the same `verse_id`.
7. A comparison column is a second attach. It does not replace the open edition.

`meta.name`, `language`, `method_scale`, `short_description`, `versification_tradition`, and `license_note` are read from the new file. Nothing in core is rewritten. A missing `verses` row means that edition has no sentence for that standard verse.

```mermaid
flowchart TD
    PICK[Pick a code] --> HAS{tr file on disk?}
    HAS -->|yes| SELECT[Mark code selected]
    HAS -->|no| GET[Copy or download]
    GET --> CHECK{meta.code matches and FTS present?}
    CHECK -->|no| FAIL[Delete the temp file]
    CHECK -->|yes| KEEP[Move into app storage]
    KEEP --> SELECT
    SELECT --> SWAP[Detach open tr, attach this one]
```





## Remove translation

Removal is the selected list plus the file. Deleting the file alone is not enough: the next launch recopies every selected `code`.

1. If this file is the open edition, attach another installed `tr-` file first and store that `code` as the open Bible. One edition stays attached while the reader is in a chapter.
2. If a comparison column uses this file, detach that column.
3. Delete `tr-{code}.sqlite` from app storage.
4. Leave `core.sqlite`, every `ui-` file, and every other `tr-` file. User notes are not in these files.
5. The licenses screen drops `license_note` for a file that is gone.
6. Drop that `code` from the selected list.

The last selected edition stays. Install another edition before removing it. A bundled resource is not deleted; only the copy in app storage is. Selecting that `code` again runs Add.

# Build

A build tool reads the STEP tab files once and writes:

- `core.sqlite` — books, standard verses, Hebrew and Greek tokens, lexicon structure, grammar codes, proper-noun graph, versification rules
- `ui-en.sqlite` — English names, glosses, lexicon articles, grammar sentences, footnotes
- one `tr-{code}.sqlite` per Bible edition that ships

The device does not parse those tab files. Adding a language later is another output file, not a new column.