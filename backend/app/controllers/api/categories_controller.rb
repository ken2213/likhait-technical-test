class Api::CategoriesController < ApplicationController
  # ---------------------------------------------------------------------------
  # Processing Hierarchy                                                  
  # ---------------------------------------------------------------------------
  # index                   (1.0) Retrieves a list of categories sorted by name.
  # create                  (2.0) Delegates parameter handling to
  #                               Categories::CreateService to persist a new 
  #                               category record.
  # category_params         (3.0) Filters, validates, and permits request attributes
  #                               via strong parameters.
  # ---------------------------------------------------------------------------

  # <Layer number> (1.0)
  #
  # <Processing name> index
  # <Function> Retrieves a list of all categories ordered alphabetically by name.
  #
  # @return [JSON] Array of category records.
  def index
    categories = Category.order(:name)
    render json: categories
  end

  # <Layer number> (2.0)
  #
  # <Processing name> create
  # <Function> Delegates parameter handling to Categories::CreateService to
  #            persist a new category record.
  #
  # @return [JSON] Created category record or validation errors.
  def create
    result = Categories::CreateService.new(category_params).call

    if result.success?
      render json: result.category, status: :created
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  private

  # <Layer number> (3.0)
  #
  # <Processing name> category_params
  # <Function> Filters, validates, and permits request attributes via strong parameters.
  #
  # @return [ActionController::Parameters] Sanitized parameters.
  def category_params
    params.require(:category).permit(:name)
  end
end
