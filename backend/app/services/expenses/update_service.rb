module Expenses
  class UpdateService
    # -------------------------------------------------------------------------
    # Processing Hierarchy                                                  
    # -------------------------------------------------------------------------
    # initialize            (1.0) Initializes the service with record ID and 
    #                             parameters.
    # call                  (2.0) Attempts to locate and update the expense 
    #                             record, returning an execution result struct.
    # -------------------------------------------------------------------------
    Result = Struct.new(:success?, :expense, :errors)

    # <Layer number> (1.0)
    #
    # <Processing name> initialize
    # <Function> Initializes the service instance with the target expense 
    #            ID and sanitized update parameters.
    #
    # @param [Integer] expense_id The unique ID of the expense record to update.
    # @param [Hash] params The permitted parameter attributes for updating the expense.
    # @return [void]
    def initialize(expense_id, params)
      @expense_id = expense_id
      @params = params
    end
  
    # <Layer number> (2.0)
    #
    # <Processing name> call
    # <Function> Locates the target Expense record and attempts to update it 
    #            inside the database, handling ActiveRecord::RecordNotFound 
    #            gracefully and returning a standardized Result struct.
    #
    # @return [Result] Struct containing success status, the expense model, and any error messages.
    def call
      expense = Expense.find(@expense_id)

      if expense.update(@params)
        Result.new(true, expense, nil)
      else
        Result.new(false, nil, expense.errors.full_messages)
      end

      rescue ActiveRecord::RecordNotFound => e
        Result.new(false, nil, [e.message])
    end
  end
end