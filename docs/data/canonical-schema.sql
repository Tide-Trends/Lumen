-- Lumen canonical local-first schema (v1)
-- Reference schema for mobile local databases and sync gateways.

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS connected_accounts (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  provider TEXT NOT NULL,
  external_user_id TEXT,
  scopes TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS songs (
  id TEXT PRIMARY KEY,
  canonical_title TEXT NOT NULL,
  canonical_artist TEXT NOT NULL,
  canonical_album TEXT,
  duration_ms INTEGER,
  isrc TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS provider_song_links (
  id TEXT PRIMARY KEY,
  song_id TEXT NOT NULL,
  provider TEXT NOT NULL,
  provider_song_id TEXT NOT NULL,
  confidence REAL NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (song_id) REFERENCES songs(id)
);

CREATE TABLE IF NOT EXISTS song_versions (
  id TEXT PRIMARY KEY,
  song_id TEXT NOT NULL,
  key_signature TEXT,
  tuning TEXT,
  capo_fret INTEGER,
  arrangement_type TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (song_id) REFERENCES songs(id)
);

CREATE TABLE IF NOT EXISTS tab_documents (
  id TEXT PRIMARY KEY,
  song_id TEXT NOT NULL,
  provider TEXT NOT NULL,
  license_type TEXT,
  quality_score REAL NOT NULL,
  source_format TEXT NOT NULL,
  storage_uri TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (song_id) REFERENCES songs(id)
);

CREATE TABLE IF NOT EXISTS playback_assets (
  id TEXT PRIMARY KEY,
  song_id TEXT NOT NULL,
  provider TEXT NOT NULL,
  asset_type TEXT NOT NULL,
  storage_uri TEXT NOT NULL,
  expires_at TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (song_id) REFERENCES songs(id)
);

CREATE TABLE IF NOT EXISTS practice_sessions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  song_id TEXT NOT NULL,
  started_at TEXT NOT NULL,
  ended_at TEXT,
  target_tempo INTEGER,
  achieved_tempo INTEGER,
  notes TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id),
  FOREIGN KEY (song_id) REFERENCES songs(id)
);

CREATE TABLE IF NOT EXISTS device_calibrations (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  device_type TEXT NOT NULL,
  calibration_type TEXT NOT NULL,
  calibration_payload TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE IF NOT EXISTS sync_jobs (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  job_type TEXT NOT NULL,
  provider TEXT,
  status TEXT NOT NULL,
  result_summary TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE INDEX IF NOT EXISTS idx_provider_song_links_song_id ON provider_song_links(song_id);
CREATE INDEX IF NOT EXISTS idx_tab_documents_song_id ON tab_documents(song_id);
CREATE INDEX IF NOT EXISTS idx_playback_assets_song_id ON playback_assets(song_id);
CREATE INDEX IF NOT EXISTS idx_practice_sessions_user_song ON practice_sessions(user_id, song_id);
