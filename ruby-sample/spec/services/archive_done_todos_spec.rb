require "rails_helper"

RSpec.describe ArchiveDoneTodos do
  it "指定した日時より前に更新された完了済みの Todo だけをアーカイブし、件数を返す" do
    old_done = Todo.create!(title: "先月終えた", status: "done", updated_at: 31.days.ago)
    new_done = Todo.create!(title: "昨日終えた", status: "done", updated_at: 1.day.ago)
    old_doing = Todo.create!(title: "先月から作業中", status: "doing", updated_at: 31.days.ago)

    count = ArchiveDoneTodos.call(before: 30.days.ago)

    expect(count).to eq(1)
    expect(old_done.reload).to be_archived
    expect(new_done.reload).not_to be_archived
    expect(old_doing.reload).not_to be_archived
  end
end
