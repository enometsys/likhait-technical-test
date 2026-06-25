require 'rails_helper'

RSpec.describe Expense, type: :model do
  let(:category) { Category.create!(name: "Food") }

  def build_expense(date:)
    Expense.new(description: "Lunch", amount: 10.00, category: category, date: date)
  end

  describe "date_not_in_future validation (BONUS-001)" do
    it "is valid for today's date" do
      expect(build_expense(date: Date.current)).to be_valid
    end

    it "is valid for a past date" do
      expect(build_expense(date: Date.current - 30)).to be_valid
    end

    it "is invalid for a future date" do
      expense = build_expense(date: Date.current + 1)

      expect(expense).not_to be_valid
      expect(expense.errors[:date]).to include("can't be in the future")
    end
  end
end
