require "rails_helper"

RSpec.describe User, type: :model do
  describe "#todos" do
    let(:user) { create(:user) }
    let!(:todo) { create(:todo, user: user) }

    before do
      create(:todo, title: "他の人の Todo")
    end

    it "自分の Todo だけを返す" do
      expect(user.todos).to eq([ todo ])
    end

    it "scope で絞り込める" do
      done = create(:todo, :done, user: user)

      expect(user.todos.done).to eq([ done ])
    end
  end
end
