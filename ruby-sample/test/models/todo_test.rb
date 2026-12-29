require "test_helper"

class TodoTest < ActiveSupport::TestCase
  test "title がなければ無効" do
    todo = Todo.new(title: "")

    assert_not todo.valid?
    assert todo.errors.of_kind?(:title, :blank)
  end

  test "status が一覧にない値なら無効" do
    todo = Todo.new(title: "牛乳を買う", status: "unknown")

    assert_not todo.valid?
    assert todo.errors.of_kind?(:status, :inclusion)
  end

  test "保存すると id に UUID v7 が入る" do
    todo = Todo.new(title: "牛乳を買う")
    assert_nil todo.id

    todo.save!

    assert_match(/\A\h{8}-\h{4}-7\h{3}-[89ab]\h{3}-\h{12}\z/, todo.id)
  end
end
