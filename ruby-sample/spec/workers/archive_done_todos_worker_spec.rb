require "rails_helper"

RSpec.describe ArchiveDoneTodosWorker do
  it "本文の before より前に更新された完了済みの Todo をアーカイブする" do
    old_done = Todo.create!(title: "先月終えた", status: "done", updated_at: "2026-11-30T12:00:00Z")
    new_done = Todo.create!(title: "今月終えた", status: "done", updated_at: "2026-12-02T12:00:00Z")

    ArchiveDoneTodosWorker.new.perform(nil, { "before" => "2026-12-01T00:00:00Z" })

    expect(old_done.reload).to be_archived
    expect(new_done.reload).not_to be_archived
  end

  it "before が日時として読めなければ例外を出す" do
    expect {
      ArchiveDoneTodosWorker.new.perform(nil, { "before" => "きのう" })
    }.to raise_error(ArgumentError)
  end
end
