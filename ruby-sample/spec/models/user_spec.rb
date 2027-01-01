require "rails_helper"

RSpec.describe User, type: :model do
  it "todos で自分の Todo だけを取得できる" do
    alice = User.create!(name: "Alice")
    bob = User.create!(name: "Bob")
    alice_todo = alice.todos.create!(title: "牛乳を買う")
    bob.todos.create!(title: "本を返す")

    expect(alice.todos).to eq([ alice_todo ])
    expect(alice_todo.user).to eq(alice)
  end
end
