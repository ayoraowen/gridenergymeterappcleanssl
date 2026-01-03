# class SessionsController < ApplicationController
#     # skip_before_action :authorize, only: [:create]
#     # skip_before_action :verify_authenticity_token
#     # POST /login
# # Original methods before Turso integration
# #   def create
# #     user = User.find_by(email: params[:email].downcase)
    
# #     if user&& user.authenticate(params[:password])
# #         session[:user_id] = user.id
# #         Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"

# #         render json: {
# #             message: "Login successful",
# #             user: user.as_json(only: [:id, :first_name, :last_name, :email])
# #         }, status: :ok
# #     else
# #         render json: { error: "Invalid email or password" }, status: :unauthorized
# #     end
# #     end

# #     def me
# #         render json: { user_id: session[:user_id], current_user: current_user }
# #     end
# #     private
    
# #     def login_params
# #   params.require(:user).permit(:email, :password)
# #   end
# # End of original methods before Turso integration


# def create
#     email = params[:email].to_s.downcase
#     password = params[:password].to_s

#     # 1️⃣ Fetch user from Turso
#     remote_user = fetch_user_from_turso(email)

#     return render json: { error: "Invalid email or password" }, status: :unauthorized unless remote_user

#     # 2️⃣ Build a temporary ActiveRecord model to use authenticate
#     user = User.new(
#       id: remote_user[:id],
#       first_name: remote_user[:first_name],
#       last_name: remote_user[:last_name],
#       email: remote_user[:email],
#       password_digest: remote_user[:password_digest]   # IMPORTANT
#     )

#     unless user.authenticate(password)
#       return render json: { error: "Invalid email or password" }, status: :unauthorized
#     end

#     # 3️⃣ Update local mirror
#     mirror_local_user(remote_user)

#     # 4️⃣ Set rails session cookie
#     session[:user_id] = user.id
#     Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"

#     render json: {
#       message: "Login successful",
#       user: user.as_json(only: [:id, :first_name, :last_name, :email])
#     }
#   end


#   def me
#     render json: {
#       user_id: session[:user_id],
#       current_user: current_user
#     }
#   end


#   private

#   ###
#   # 🔥 Fix: Works with all Turso row formats
#   ###
#   def fetch_user_from_turso(email)
#   sql = <<~SQL
#     SELECT id, first_name, last_name, email, password_digest
#     FROM users
#     WHERE email = ?
#     LIMIT 1
#   SQL

#   result = TursoClient.run(sql, [email])
#   Rails.logger.info "🔍 Parsed Turso result: #{result.inspect}"

#   # Navigate real structure
#   rows = result
#            .dig("results", 0, "response", "result", "rows")

#   return nil if rows.nil? || rows.empty?

#   flat = rows.first.map { |col| col["value"] }

#   {
#     id: flat[0].to_i,
#     first_name: flat[1],
#     last_name: flat[2],
#     email: flat[3],
#     password_digest: flat[4]
#   }
# rescue => e
#   Rails.logger.error "❌ fetch_user_from_turso failed: #{e.message}"
#   nil
# end



#   def mirror_local_user(hash)
#     user = User.find_or_initialize_by(id: hash[:id])
#     user.assign_attributes(hash)
#     user.save(validate: false)
#   end



# end

# class SessionsController < ApplicationController
#   skip_before_action :authenticate_request, only: [:create]

#   def create
#     email = params[:email].to_s.downcase
#     password = params[:password].to_s

#     remote_user = fetch_user_from_turso(email)
#     return render json: { error: "Invalid email or password" }, status: :unauthorized unless remote_user

#     user = User.new(
#       id: remote_user[:id],
#       first_name: remote_user[:first_name],
#       last_name: remote_user[:last_name],
#       email: remote_user[:email],
#       password_digest: remote_user[:password_digest]
#     )

#     unless user.authenticate(password)
#       return render json: { error: "Invalid email or password" }, status: :unauthorized
#     end

#     # Mirror locally (optional)
#     mirror_local_user(remote_user)

#     token = JwtService.encode({user_id: user.id})#LATER DISCOVERED THIS IS WHERE THE ERROR WAS COMING FROM, HAD NOT PUT ARGUMENT IN A HASH
#     render json: {
#       message: "Login successful",
#       token: token,
#       user: user.as_json(only: [:id, :first_name, :last_name, :email])
#     }, status: :ok
#   end

#   # ... fetch_user_from_turso and mirror_local_user methods unchanged

#     private

#   ###
#   # 🔥 Fix: Works with all Turso row formats
#   ###
#   def fetch_user_from_turso(email)
#   sql = <<~SQL
#     SELECT id, first_name, last_name, email, password_digest
#     FROM users
#     WHERE email = ?
#     LIMIT 1
#   SQL

#   result = TursoClient.run(sql, [email])
#   Rails.logger.info "🔍 Parsed Turso result: #{result.inspect}"

#   # Navigate real structure
#   rows = result
#            .dig("results", 0, "response", "result", "rows")

#   return nil if rows.nil? || rows.empty?

#   flat = rows.first.map { |col| col["value"] }

#   {
#     id: flat[0].to_i,
#     first_name: flat[1],
#     last_name: flat[2],
#     email: flat[3],
#     password_digest: flat[4]
#   }
# rescue => e
#   Rails.logger.error "❌ fetch_user_from_turso failed: #{e.message}"
#   nil
# end



#   def mirror_local_user(hash)
#     user = User.find_or_initialize_by(id: hash[:id])
#     user.assign_attributes(hash)
#     user.save(validate: false)
#   end
# end

class SessionsController < ApplicationController
  skip_before_action :authenticate_request, only: [:create]
# # Original methods before Turso integration modified for Supabase
  def create
    user = User.find_by(email: params[:email].downcase)
    
    if user&& user.authenticate(params[:password])
        token = JwtService.encode({user_id: user.id})
        render json: {
            message: "Login successful",
            token:,#you could also write token: token,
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
    
    def login_params
  params.require(:user).permit(:email, :password)
  end
# # End of original methods before Turso integration modified for Supabase

end

      