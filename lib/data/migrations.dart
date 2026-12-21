/// Ordered schema migrations. The DB version (`PRAGMA user_version`) equals
/// the number of migrations applied.
///
/// To change the schema: APPEND a new entry. Never edit or reorder old ones.
const migrations = <String>[
  // v1: raw captured quotes. See docs/db_schema.md.
  '''
  CREATE TABLE raw_input (
    id         TEXT PRIMARY KEY,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    text       TEXT NOT NULL,
    source     TEXT,
    app        TEXT,
    why_note   TEXT
  )
  ''',
  // v2: LLM connection settings, one row per role (currently 'decision').
  '''
  CREATE TABLE llm_config (
    name     TEXT PRIMARY KEY,
    base_url TEXT NOT NULL,
    api_key  TEXT NOT NULL,
    model    TEXT NOT NULL
  )
  ''',
  // v3: user-editable categories. Names are unique, case-insensitive.
  '''
  CREATE TABLE categories (
    id   INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE COLLATE NOCASE
  )
  ''',
  // v4: starting categories (one statement per migration).
  '''
  INSERT INTO categories (name) VALUES
    ('AI'), ('Programming'), ('Software Design'), ('Best Practices'),
    ('Product'), ('Leadership'), ('Business'), ('Philosophy'),
    ('Productivity'), ('Writing')
  ''',
  // v5: category of a captured quote. NULL = uncategorized.
  '''
  ALTER TABLE raw_input ADD COLUMN category_id INTEGER
    REFERENCES categories(id) ON DELETE SET NULL
  ''',
  // v6: user-chosen global hotkeys, one row per action. No row = default.
  '''
  CREATE TABLE hotkeys (
    action    TEXT PRIMARY KEY,
    key       INTEGER NOT NULL,
    modifiers TEXT NOT NULL,
    key_label TEXT NOT NULL
  )
  ''',
];
