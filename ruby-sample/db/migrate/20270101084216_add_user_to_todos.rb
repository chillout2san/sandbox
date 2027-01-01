class AddUserToTodos < ActiveRecord::Migration[8.1]
  def change
    # 既存の Todo には持ち主がいないので、NULL を許す
    add_reference :todos, :user, type: :string, limit: 36, null: true, foreign_key: true
  end
end
