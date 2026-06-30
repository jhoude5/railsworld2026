class CreateBoosts < ActiveRecord::Migration[8.0]
  def change
    create_table :boosts do |t|
      t.references :message, null: false, foreign_key: true
      t.references :booster, null: false, foreign_key: {to_table: :users}
      t.string :content, null: false
      t.timestamps
    end
  end
end
