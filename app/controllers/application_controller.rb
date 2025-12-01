class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # allow_browser versions: :modern
  # include ActionController::Cookies
  skip_before_action :verify_authenticity_token
  # protect_from_forgery with: :null_session
  # before_action :set_csrf_cookie
  # include ActionController::Cookies
  # before_action :current_user


#  def current_user
#     @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
#   end

  # private

  # def set_csrf_cookie
  #   cookies["CSRF-TOKEN"] = form_authenticity_token
  # end
end
