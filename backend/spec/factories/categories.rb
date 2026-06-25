FactoryBot.define do
  factory :category do
    # CRITIQUE: a unique sequence so building several categories doesn't trip the
    # name uniqueness constraint.
    sequence(:name) { |n| "Category #{n}" }
  end
end
