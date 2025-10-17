class SessionsController < ApplicationController
    # skip_before_action :authorize, only: [:create]
    # skip_before_action :verify_authenticity_token
    # POST /login
  def create
    user = User.find_by(email: params[:email].downcase)
    
    if user&& user.authenticate(params[:password])
        session[:user_id] = user.id
        Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"

        render json: {
            message: "Login successful",
            user: user.as_json(only: [:id, :first_name, :last_name, :email])
        }, status: :ok
    else
        render json: { error: "Invalid email or password" }, status: :unauthorized
    end
    end

    def me
        render json: { user_id: session[:user_id], current_user: current_user }
    end
    private
    
#     def login_params
#   params.require(:user).permit(:email, :password)
#   end
end
      