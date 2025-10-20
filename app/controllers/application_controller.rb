class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :record_invalid
  rescue_from StandardError, with: :internal_server_error

  private

  def record_not_found(exception)
    render json: {
      error: 'Record not found',
      message: exception.message,
      type: 'ActiveRecord::RecordNotFound'
    }, status: :not_found
  end

  def record_invalid(exception)
    render json: {
      error: 'Validation failed',
      message: exception.message,
      errors: exception.record.errors.full_messages,
      type: 'ActiveRecord::RecordInvalid'
    }, status: :unprocessable_entity
  end

  def internal_server_error(exception)
    render json: {
      error: 'Internal server error',
      message: exception.message,
      type: exception.class.name
    }, status: :internal_server_error
  end
end
