class Todo < ApplicationRecord
  include Archivable

  belongs_to :user, optional: true

  enum :status, { todo: "todo", doing: "doing", done: "done" }, validate: true

  validates :title, presence: true

  before_create { self.id ||= SecureRandom.uuid_v7 }
end
