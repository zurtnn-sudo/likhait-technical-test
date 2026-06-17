require 'rails_helper'

RSpec.describe "Api::Expenses", type: :request do
  let!(:food_category) { Category.create!(name: "Food") }
  let!(:transport_category) { Category.create!(name: "Transport") }

  describe "GET /api/expenses" do
  let!(:expense1) { Expense.create!(description: "Lunch", amount: 100.00, category: food_category, date: Date.today) }
  let!(:expense2) { Expense.create!(description: "Taxi", amount: 50.00, category: transport_category, date: Date.today) }

    it "returns all expenses with category information" do
      get "/api/expenses"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(2)
    end

    it "returns expenses ordered by date descending, newest entry first within the same day" do
      get "/api/expenses"

      json = JSON.parse(response.body)
      # Both expenses share today's date, so the most recently created one wins the tie.
      expect(json.first["id"]).to eq(expense2.id)
      expect(json.last["id"]).to eq(expense1.id)
    end

    it "sorts by expense date, not by creation time" do
      # Created last (newest created_at) but dated furthest in the past, so when
      # ordering by date it must sort to the bottom rather than the top.
      oldest_dated = Expense.create!(
        description: "Backdated entry recorded now",
        amount: 25.00,
        category: food_category,
        date: Date.today - 10
      )

      get "/api/expenses"

      json = JSON.parse(response.body)
      expect(json.last["id"]).to eq(oldest_dated.id)
    end

    it "filters by the expense date when year and month are provided" do
      in_range = Expense.create!(description: "March expense", amount: 10.00, category: food_category, date: Date.new(2026, 3, 15))
      Expense.create!(description: "April expense", amount: 10.00, category: food_category, date: Date.new(2026, 4, 1))

      get "/api/expenses", params: { year: 2026, month: 3 }

      json = JSON.parse(response.body)
      expect(json.map { |e| e["id"] }).to contain_exactly(in_range.id)
    end
  end

  describe "POST /api/expenses" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          expense: {
            description: "Team Lunch",
            amount: 150.50,
            category_id: food_category.id,
            date: Date.today
          }
        }
      end

      it "creates a new expense" do
        expect {
          post "/api/expenses", params: valid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["description"]).to eq("Team Lunch")
        expect(json["amount"]).to eq(150.5)
      end
    end

    context "with invalid parameters" do
      it "with negative amounts" do
        invalid_params = {
          expense: {
            description: "Invalid expense",
            amount: -100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "with empty descriptions" do
        invalid_params = {
          expense: {
            description: "",
            amount: 100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end
    end
  end
end
