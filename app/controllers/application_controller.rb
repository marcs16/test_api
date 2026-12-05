class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
  rescue_from ActionController::ParameterMissing, with: :parameter_missing

  private

  def record_invalid(error)
    render json: {
      error: {
        code: "validation_error",
        details: error.record.errors.to_hash
      }
    }, status: :unprocessable_entity
  end

  def record_not_found(error)
    render json: {
      error: {
        code: "not_found",
        message: error.message
      }
    }, status: :not_found
  end

  def parameter_missing(error)
    render json: {
      error: {
        code: "parameter_missing",
        message: error.message
      }
    }, status: :unprocessable_entity
  end
end
