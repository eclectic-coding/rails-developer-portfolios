class CreateLikes < ActiveRecord::Migration[8.1]
  def change
    create_table :likes do |t|
      t.references :portfolio, null: false, foreign_key: true, index: false
      t.string :visitor_digest, null: false
      t.timestamps
    end
    add_index :likes, [ :portfolio_id, :visitor_digest ], unique: true

    add_column :portfolios, :likes_count, :integer, null: false, default: 0
  end
end
