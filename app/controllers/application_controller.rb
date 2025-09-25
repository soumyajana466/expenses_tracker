class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception, unless: -> { request.format.json? }
  
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  
  def not_found
    respond_to do |format|
      format.html { redirect_to root_path, alert: "Not found" }
      format.json { render json: { error: "Not found" }, status: :not_found }
    end
  end
end