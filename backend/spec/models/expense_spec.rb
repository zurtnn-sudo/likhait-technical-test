require 'rails_helper'

RSpec.describe Expense, type: :model do
  let(:category) { Category.create!(name: "Food") }

  def build_expense(date:)
    Expense.new(description: "Lunch", amount: 10.00, category: category, date: date)
  end

  describe "date validation" do
    it "is valid when dated today" do
      expect(build_expense(date: Date.current)).to be_valid
    end

    it "is valid when dated in the past" do
      expect(build_expense(date: Date.current - 1)).to be_valid
    end

    it "is invalid when dated in the future" do
      expense = build_expense(date: Date.current + 1)
      expect(expense).not_to be_valid
      expect(expense.errors[:date]).to include("can't be in the future")
    end
  end
end
