class CreateTasks < ActiveRecord::Migration[8.0]
  def change
    create_table :tasks do |t|
      t.references :project, null: false, foreign_key: true
      t.string :title
      t.text :description_md
      t.integer :status
      t.integer :priority
      t.date :start_on
      t.date :due_on
      t.integer :progress
      t.integer :position

      t.timestamps
    end
  end
end
