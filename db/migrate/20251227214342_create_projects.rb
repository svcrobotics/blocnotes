class CreateProjects < ActiveRecord::Migration[8.0]
  def change
    create_table :projects do |t|
      t.string :name
      t.text :description_md
      t.integer :status

      t.timestamps
    end
  end
end
