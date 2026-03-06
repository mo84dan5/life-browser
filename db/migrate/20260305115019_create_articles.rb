class CreateArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :articles do |t|
      t.string :title, null: false
      t.string :slug, null: false, index: { unique: true }
      t.text :body, default: ""
      t.string :status, null: false, default: "draft"

      t.timestamps
    end

    add_index :articles, :status
    add_index :articles, :created_at
  end
end
