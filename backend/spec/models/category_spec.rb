require 'rails_helper'

RSpec.describe Category, type: :model do
  describe "validations" do
    it "is valid with a name" do
      expect(Category.new(name: "Food")).to be_valid
    end

    it "is invalid without a name" do
      category = Category.new(name: nil)
      expect(category).not_to be_valid
      expect(category.errors[:name]).to be_present
    end

    it "is invalid when the name exceeds 100 characters" do
      expect(Category.new(name: "a" * 101)).not_to be_valid
    end

    it "is invalid when the name duplicates an existing one (case-insensitive)" do
      Category.create!(name: "Food")
      expect(Category.new(name: "food")).not_to be_valid
    end
  end
end
