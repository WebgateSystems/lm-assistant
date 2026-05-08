class CreateAccessTokens < ActiveRecord::Migration[8.0]
  def change
    create_table :access_tokens, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string :token, null: false
      t.boolean :active, default: true

      t.timestamps
    end
    add_index :access_tokens, :token, unique: true
  end
end
