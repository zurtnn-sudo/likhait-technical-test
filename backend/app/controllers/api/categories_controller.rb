class Api::CategoriesController < ApplicationController
  def index
    categories = Category.order(:name)
    render json: categories
  end

  def create
    category = Category.new(category_params)

    if category.save
      render json: category, status: :created
    else
      render json: { errors: category.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    # The uniqueness validation can be bypassed by a race between two requests;
    # the DB unique index is the final guard. Return the same 422 shape rather
    # than letting it surface as a 500.
    render json: { errors: [ "Name has already been taken" ] }, status: :unprocessable_entity
  end

  private

  def category_params
    params.require(:category).permit(:name)
  end
end
