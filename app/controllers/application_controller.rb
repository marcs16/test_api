class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
  rescue_from ActionController::ParameterMissing, with: :parameter_missing

  private

  def record_invalid(error)
    render_error(
      code: 'record_invalid',
      status: :unprocessable_entity,
      details: error.record.errors.to_hash
    )
  end

  def record_not_found(error)
    render_error(
      code: 'record_not_found',
      status: :not_found,
      message: error.message
    )
  end

  def parameter_missing(error)
    render_error(
      code: 'parameter_missing',
      status: :bad_request,
      message: error.message
    )
  end

  def render_error(code:, status:, message: nil, details: nil)
    error =  {code: code }
    error[:message] = message if message.present?
    error[:details] = details if details.present?

    render json: { error: error }, status: status
  end
end
