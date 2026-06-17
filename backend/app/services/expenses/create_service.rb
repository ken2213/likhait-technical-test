module Expenses
  class CreateService
    # -------------------------------------------------------------------------
    # Processing Hierarchy                                                  
    # -------------------------------------------------------------------------
    # initialize           (1.0) Initializes the service with input parameters.
    # call                 (2.0) Attempts to build and persist the expense 
    #                            record, returning an execution result struct.
    # -------------------------------------------------------------------------

    # A simple struct to return execution results back to the controller
    Result = Struct.new(:success?, :expense, :errors)

    # <Layer number> (1.0)
    #
    # <Processing name> initialize
    # <Function> Initializes the service instance with the sanitized expense 
    #            parameters.
    #
    # @param [Hash] params The permitted parameter attributes for the new expense.
    # @return [void]
    def initialize(params)
      @params = params
    end

    # <Layer number> (2.0)
    #
    # <Processing name> call
    # <Function> Attempts to build and persist a new Expense record inside the 
    #            database,returning a standardized Result struct indicating 
    #            success or failure.
    #
    # @return [Result] Struct containing success status, the expense model, and any error messages.
    def call
      expense = Expense.new(@params)

      if expense.save
        Result.new(true, expense, nil)
      else
        Result.new(false, nil, expense.errors.full_messages)
      end
    end
  end
end