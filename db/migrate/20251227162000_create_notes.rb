class CreateNotes < ActiveRecord::Migration[8.0]
  def change
    create_table :notes do |t|
      t.string :title
      t.text :body_md
      t.text :body_html
      t.integer :status, null: false, default: 0

      t.timestamps
    end
  end
end
