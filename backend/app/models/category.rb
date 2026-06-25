class Category < ApplicationRecord
  has_many :expenses, dependent: :destroy

  # Trim surrounding whitespace before validation/persistence so " Food " and
  # "Food" are treated as the same category.
  normalizes :name, with: ->(name) { name.to_s.strip }

  # Name is required and must be unique. case_sensitive: false mirrors the
  # MySQL utf8mb4_0900_ai_ci collation (which already treats "food"/"Food" as
  # equal) so the app surfaces a friendly 422 instead of a raw DB index error.
  validates :name, presence: true, uniqueness: { case_sensitive: false }
end
