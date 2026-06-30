class CreateWebhooks < ActiveRecord::Migration[8.0]
  def change
    create_table :webhooks do |t|
      t.references :creator, foreign_key: {to_table: :users}
      t.string :name, null: false
      t.string :url, null: false
      t.string :token, null: false
      t.boolean :enabled, null: false, default: true
      t.timestamps
    end
  end
end
