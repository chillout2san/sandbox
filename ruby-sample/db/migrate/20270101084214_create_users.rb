class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users, id: { type: :string, limit: 36 } do |t|
      t.string :name, null: false

      t.timestamps
    end
  end
end
