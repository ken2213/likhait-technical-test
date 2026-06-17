module Categories
  class CreateService
    # -------------------------------------------------------------------------
    # Processing Hierarchy                                                  
    # -------------------------------------------------------------------------
    # initialize              (1.0) Initializes the service with 
    #                               input parameters.
    # call                    (2.0) Attempts to build and persist the category 
    #                               record, returning an execution result 
    #                               struct.
    # -------------------------------------------------------------------------

    Result = Struct.new(:success?, :category, :errors)

    # <Layer number> (1.0)
    #
    # <Processing name> initialize
    # <Function> Initializes the service instance with the sanitized 
    #            category parameters.
    #
    # @param [Hash] params The permitted parameter attributes for the new category.
    # @return [void]
    def initialize(params)
      @params = params
    end

    # <Layer number> (2.0)
    #
    # <Processing name> call
    # <Function> Attempts to build and persist a new Category record in the 
    #            database, returning a standardized Result struct.
    #
    # @return [Result] Struct containing success status, category model, and errors.
    def call
      category = Category.new(@params)

      if category.save
        Result.new(true, category, nil)
      else
        Result.new(false, nil, category.errors.full_messages)
      end
    end
  end
end