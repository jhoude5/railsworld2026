class CreateRooms < ActiveRecord::Migration[8.0]
  def change
    create_table :rooms do |t|
      t.string :type, null: false
      t.string :name
      t.references :creator, null: false, foreign_key: {to_table: :users}
      t.timestamps
    end
  end
end
