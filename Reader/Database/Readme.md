# Mobile Database (SQLite, on-device)

Related links:

- [Pre-installed DBs](./pre-installed.md): DB build pipeline & one-time install in Reader app
- [STEP Database](../../Library/STEP-datasets.md): All column meanings and source rows (tables below names the section it was built from)
- [Library DB](./library-db.md): DB information - columns, relations

### `bookmarks`, `highlights`, `notes`

User data — lives in `user-data.sqlite`, CloudKit-synced.

`bookmarks`: `id, verse_id, created_at`  
`highlights`: `id, verse_id, translation_id, start_word_index, end_word_index, color, created_at`  
`notes`: `id, verse_id NULL, article_id NULL, body, created_at, updated_at` (exactly one of `verse_id`/`article_id` set)