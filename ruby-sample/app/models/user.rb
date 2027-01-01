class User < ApplicationRecord
  has_many :todos

  validates :name, presence: true

  before_create { self.id ||= SecureRandom.uuid_v7 }
end
