class CreateMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :messages do |t|
      t.references :room, null: false, foreign_key: true
      t.references :creator, null: false, foreign_key: {to_table: :users}
      t.string :client_message_id
      t.timestamps
    end

    add_index :messages, :client_message_id, unique: true

    # SQLite FTS5 virtual table for full-text search on message body
    reversible do |dir|
      dir.up do
        execute <<~SQL
          CREATE VIRTUAL TABLE message_search_index
          USING fts5(body, content='action_text_rich_texts', content_rowid='id', tokenize='porter ascii');
        SQL

        execute <<~SQL
          CREATE TRIGGER message_search_index_insert AFTER INSERT ON action_text_rich_texts
          WHEN new.record_type = 'Message' BEGIN
            INSERT INTO message_search_index(rowid, body) VALUES (new.id, new.body);
          END;
        SQL

        execute <<~SQL
          CREATE TRIGGER message_search_index_update AFTER UPDATE ON action_text_rich_texts
          WHEN new.record_type = 'Message' BEGIN
            INSERT INTO message_search_index(message_search_index, rowid, body) VALUES('delete', old.id, old.body);
            INSERT INTO message_search_index(rowid, body) VALUES (new.id, new.body);
          END;
        SQL

        execute <<~SQL
          CREATE TRIGGER message_search_index_delete AFTER DELETE ON action_text_rich_texts
          WHEN old.record_type = 'Message' BEGIN
            INSERT INTO message_search_index(message_search_index, rowid, body) VALUES('delete', old.id, old.body);
          END;
        SQL
      end

      dir.down do
        execute "DROP TRIGGER IF EXISTS message_search_index_delete"
        execute "DROP TRIGGER IF EXISTS message_search_index_update"
        execute "DROP TRIGGER IF EXISTS message_search_index_insert"
        execute "DROP TABLE IF EXISTS message_search_index"
      end
    end
  end
end
