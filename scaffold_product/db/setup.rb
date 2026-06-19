require 'sqlite3'

DB_PATH = File.join(__dir__, 'products.db')

def setup_database
  db = SQLite3::Database.new(DB_PATH)
  db.execute <<~SQL
    CREATE TABLE IF NOT EXISTS products (
      id      INTEGER PRIMARY KEY AUTOINCREMENT,
      name    TEXT    NOT NULL,
      price   REAL    NOT NULL DEFAULT 0.0,
      stock   INTEGER NOT NULL DEFAULT 0,
      created_at TEXT DEFAULT (datetime('now'))
    );
  SQL
  puts "✓ Veritabanı hazır: #{DB_PATH}"
  db.close
end

setup_database if __FILE__ == $0
