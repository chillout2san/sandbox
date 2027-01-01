FactoryBot.define do
  factory :todo do
    title { "牛乳を買う" }
    user

    trait :done do
      status { "done" }
    end
  end
end
