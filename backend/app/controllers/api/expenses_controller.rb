class Api::ExpensesController < ApplicationController
  def index
    expenses = Expense.includes(:category).order(created_at: :desc)

    if params[:year].present? && params[:month].present?
      year = params[:year].to_i
      month = params[:month].to_i

      start_date = Date.new(year, month, 1)
      end_date = start_date.end_of_month

      # CRITIQUE: filter by the expense `date`, not `created_at`. Filtering by the
      # insertion timestamp meant a back-dated expense (entered now, dated in a
      # previous month) was attributed to the current month and missing from its
      # real month. (The ordering fix lives in the BUG-001 PR.)
      expenses = expenses.where(date: start_date..end_date)
    end

    render json: expenses.map { |expense| format_expense(expense) }
  end

  def create
    expense = Expense.new(expense_params)

    if expense.save
      render json: format_expense(expense), status: :created
    else
      render json: { errors: expense.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    expense = Expense.find(params[:id])

    if expense.update(expense_params)
      render json: format_expense(expense)
    else
      render json: { errors: expense.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    expense = Expense.find(params[:id])
    expense.destroy
    head :no_content
  end

  private

  def expense_params
    params.require(:expense).permit(:description, :amount, :category_id, :date)
  end

  def format_expense(expense)
    {
      id: expense.id,
      description: expense.description,
      # CRITIQUE: keep the BigDecimal (Rails serializes it as a JSON string, e.g.
      # "150.50") instead of `.to_f`. Converting money to a binary float risks
      # rounding errors; the string preserves the exact 2-decimal value. The
      # frontend coerces with Number() where it does arithmetic.
      amount: expense.amount,
      category: expense.category.name,
      date: expense.date.to_s,
      created_at: expense.created_at,
      updated_at: expense.updated_at
    }
  end
end
