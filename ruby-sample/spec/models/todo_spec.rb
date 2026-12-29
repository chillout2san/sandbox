require "rails_helper"

RSpec.describe Todo, type: :model do
  describe "バリデーション" do
    it "title が空なら無効になる" do
      todo = Todo.new(title: "")

      expect(todo).not_to be_valid
      expect(todo.errors).to be_of_kind(:title, :blank)
    end

    it "status が一覧にない値なら無効になる" do
      todo = Todo.new(title: "牛乳を買う", status: "unknown")

      expect(todo).not_to be_valid
      expect(todo.errors).to be_of_kind(:status, :inclusion)
    end
  end

  describe "保存" do
    it "id に UUID v7 が入る" do
      todo = Todo.new(title: "牛乳を買う")
      expect(todo.id).to be_nil

      todo.save!

      expect(todo.id).to match(/\A\h{8}-\h{4}-7\h{3}-[89ab]\h{3}-\h{12}\z/)
    end
  end
end
