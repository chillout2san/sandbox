class CreateTodos < ActiveRecord::Migration[8.1]
  def change
    create_table :todos, id: { type: :string, limit: 36 } do |t|
      t.string :title, null: false
      t.text :content
      t.string :status, null: false, default: "todo"
      t.boolean :archived, null: false, default: false
      t.date :due_date

      t.timestamps
    end
  end
end
