Contents:
- [Pre-installation](#pre-installation): Files from resources



# Pre-installation

2. Delete used files (from 1. step); only when verified that everything installed

## Every app start

Verify DB is set up. If not — install from resources; if no files in resources — download.
*Files from resources: [library](./library-db.md), [user](./user-db.md)*

```mermaid
flowchart TD
    START[App Starts] --> DB_STATUS{Is DB Installed?} -->|Yes| DB_INSTALLED[Ready to continue]
    DB_STATUS -->|No| FILES_STATUS{Have DB files?} -->|Yes| INSTALL[Install Files]
    FILES_STATUS -->|No| DOWNLOAD[Download Files] --> FILES_STATUS
    INSTALL --> DELETE[Delete files] --> DB_INSTALLED
```



One read-only SQLite file (`bible-content.sqlite`, built at compile time from the STEP tab-files — see build note at the bottom) ships as an app resource. A second, small, CloudKit-synced SQLite file (`user-data.sqlite`) holds everything the user creates. **They are never merged**: content is reinstalled on every update, user data is never touched by a content update.

# Build Pipeline
Content DB generation

The STEP .txt files are parsed once, offline, by a small Swift command-line tool (shares models with the app target) that emits bible-content.sqlite as a build artifact — committed to the repo or downloaded by CI, never parsed on a user's device. This keeps app launch free of any TSV parsing and lets the ETL step run STEP's Tests rule engine (TVTMS) and disambiguation joins (TIPNR ↔ TBESG/TBESH) once instead of per-install.