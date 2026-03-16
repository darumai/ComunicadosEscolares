class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActionController::ParameterMissing, with: :render_bad_request

  private

  def current_school
    school_id = request.headers["X-School-Id"]
    raise ActionController::ParameterMissing, "X-School-Id header is required" if school_id.blank?

    @current_school ||= School.find(school_id)
  end

  def current_guardian
    guardian_id = request.headers["X-Guardian-Id"]
    raise ActionController::ParameterMissing, "X-Guardian-Id header is required" if guardian_id.blank?

    @current_guardian ||= Guardian.find(guardian_id)
  end

  def render_not_found(exception)
    render json: { error: exception.message }, status: :not_found
  end

  def render_bad_request(exception)
    render json: { error: exception.message }, status: :bad_request
  end
end
