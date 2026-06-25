FactoryBot.define do
  factory :expense do
    description { "MyString" }
    amount { "9.99" }
    date { Date.current }
    association :category
    # CRITIQUE: removed `payer_name` (no such column on `expenses`) and the
    # `category { nil }` (category_id is NOT NULL); building this factory would
    # have raised. Now it produces a valid expense.
  end
end
