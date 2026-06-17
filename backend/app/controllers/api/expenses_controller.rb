class Api::ExpensesController < ApplicationController
  # ---------------------------------------------------------------------------
  # Processing Hierarchy                                                  
  # ---------------------------------------------------------------------------
  # index                   (1.0) Retrieves a list of expenses, optionally 
  #                               filtered by year and month, sorted by 
  #                               transaction date in descending order.
  # create                  (2.0) Delegates parameter handling to
  #                               Expenses::CreateService to persist a new 
  #                               expense record.
  # update                  (3.0) Delegates parameters and record ID to
  #                               Expenses::UpdateService to modify an existing
  #                               expense record.
  # destroy                 (4.0) Locates and permanently deletes an expense 
  #                               record by its ID.
  # expense_params          (5.0) Filters, validates, and permits request 
  #                               attributes via strong parameters.
  # format_expense          (6.0) Serializes and structures a single 
  #                               ActiveRecord expense model instance into a 
  #                               clean, uniform Hash.
  # ---------------------------------------------------------------------------

  # <Layer number> (1.0)
  #
  # <Processing name> index
  # <Function> Retrieves a list of expenses, optionally filtered by year and
  #            month, sorted by transaction date in descending order.
  #
  # @return [JSON] Array of formatted expense records.
  def index
    expenses = Expense.includes(:category).order(date: :desc, created_at: :desc)

    if params[:year].present? && params[:month].present?
      year = params[:year].to_i
      month = params[:month].to_i

      start_date = Date.new(year, month, 1)
      end_date = start_date.end_of_month

      expenses = expenses.where(date: start_date..end_date)
    end

    render json: expenses.map { |expense| format_expense(expense) }
  end

  # <Layer number> (2.0)
  #
  # <Processing name> create
  # <Function> Delegates parameter handling to Expenses::CreateService to
  #            persist a new expense record.
  #
  # @return [JSON] Formatted expense record or validation error messages.
  def create
    result = Expenses::CreateService.new(expense_params).call

    if result.success?
      render json: format_expense(result.expense), status: :created
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  # <Layer number> (3.0)
  #
  # <Processing name> update
  # <Function> Delegates parameters and record ID to Expenses::UpdateService to
  #            modify an existing expense record.
  #
  # @return [JSON] Updated expense record or validation error messages.
  def update
    # Call our dedicated update service
    result = Expenses::UpdateService.new(params[:id], expense_params).call

    if result.success?
      render json: format_expense(result.expense)
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  # <Layer number> (4.0)
  #
  # <Processing name> destroy
  # <Function> Locates and permanently deletes an expense record by its ID.
  #
  # @return [void] HTTP status code 204 No Content
  def destroy
    expense = Expense.find(params[:id])
    expense.destroy
    head :no_content
  end

  private

  # <Layer number> (5.0)
  #
  # <Processing name> expense_params
  # <Function> Filters, validates, and permits request attributes via strong parameters.
  #
  # @return [ActionController::Parameters] Sanitized parameters.
  def expense_params
    params.require(:expense).permit(:description, :amount, :category_id, :date)
  end

  # <Layer number> (6.0)
  #
  # <Processing name> format_expense
  # <Function> Serializes and structures a single ActiveRecord expense model 
  #            instance into a clean, uniform Hash.
  #
  # @param [Expense] expense The ActiveRecord model instance.
  # @return [Hash] Formatted expense data.
  def format_expense(expense)
    {
      id: expense.id,
      description: expense.description,
      amount: expense.amount.to_f,
      category: expense.category.name,
      date: expense.date.to_s,
      created_at: expense.created_at,
      updated_at: expense.updated_at
    }
  end
end
