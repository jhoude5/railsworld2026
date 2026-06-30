class CreateMemberships < ActiveRecord::Migration[8.0]
  def change
    create_table :memberships do |t|
      t.references :room, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :involvement, null: false, default: "mentions"
      t.datetime :connected_at
      t.integer :connections, null: false, default: 0
      t.datetime :unread_at
      t.timestamps
    end

    add_index :memberships, [:room_id, :user_id], unique: true
  end
end
