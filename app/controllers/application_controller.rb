# # class ApplicationController < ActionController::Base
# #   # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
# #   # allow_browser versions: :modern
# #   include ActionController::Cookies
# #   skip_before_action :verify_authenticity_token
# #   # protect_from_forgery with: :null_session
# #   # before_action :set_csrf_cookie
# #   # include ActionController::Cookies
# #   # before_action :current_user


# # #  def current_user
# # #     @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
# # #   end

# #   # private

# #   # def set_csrf_cookie
# #   #   cookies["CSRF-TOKEN"] = form_authenticity_token
# #   # end






# # end
# class ApplicationController < ActionController::API
#   before_action :authenticate_request

#   attr_reader :current_user

 

#   private

#   def authenticate_request
#     token = bearer_token_from_header
#     return render json: { error: 'Missing token' }, status: :unauthorized unless token

#     begin
#       payload = JwtService.decode(token)
#       @current_user = User.find_by(id: payload[:user_id])
#       render json: { error: 'Invalid token' }, status: :unauthorized unless @current_user
#     rescue JWT::ExpiredSignature
#       render json: { error: 'Token expired' }, status: :unauthorized
#     rescue => e
#       Rails.logger.info("JWT decode error: #{e.message}")
#       render json: { error: 'Invalid token' }, status: :unauthorized
#     end
#   end

#   def bearer_token_from_header
#     auth_header = request.headers['Authorization']
#     return nil unless auth_header.present?
#     parts = auth_header.split(' ')
#     return nil unless parts.length == 2 && parts[0] == 'Bearer'
#     parts[1]
#   end

#   def current_user
#     @current_user
#   end
# end

#THE JWT PAYLOAD ABOVE WAS CAUSING ISSUES IN METERS CONTROLLER SO REFACTORING IT AS BELOW 
class ApplicationController < ActionController::API
  before_action :authenticate_request

  attr_reader :current_user, :jwt_payload

  private

  def authenticate_request
    token = extract_bearer_token
    return render json: { error: 'Missing token' }, status: :unauthorized unless token

    begin
      @jwt_payload = JwtService.decode(token) # <— store payload for controllers
      @current_user = User.find_by(id: @jwt_payload[:user_id])

      return render json: { error: 'Invalid token' }, status: :unauthorized unless @current_user

    rescue JWT::ExpiredSignature
      render json: { error: 'Token expired' }, status: :unauthorized
    rescue => e
      Rails.logger.error("JWT decode error: #{e.message}")
      render json: { error: 'Invalid token' }, status: :unauthorized
    end
  end

  def extract_bearer_token
    header = request.headers['Authorization']
    return nil unless header.present?

    parts = header.split(" ")
    return nil unless parts.length == 2 && parts.first == "Bearer"

    parts.last
  end
end
