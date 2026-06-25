class Expense < ApplicationRecord
  belongs_to :category

  # BONUS-001: an expense records money already spent, so its date can be today
  # or earlier, never the future. Enforced server-side as the source of truth
  # (the client also disables future dates in the picker).
  validate :date_not_in_future

  private

  def date_not_in_future
    return if date.blank?

    errors.add(:date, "can't be in the future") if date > Date.current
  end
end
