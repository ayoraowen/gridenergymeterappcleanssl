# class UsersController < ApplicationController
#     # Original create method before Turso integration
#     # def create
#     #     user = User.new(user_params)
#     #     if user.save
#     #         session[:user_id] = user.id
#     #         render json: { message: 'User created successfully' }, status: :created
#     #     else
#     #         render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
#     #     end
#     # end

#     # private

#     # def user_params
#     #     params.require(:user).permit(:first_name, :last_name, :email, :password, :password_confirmation)
#     # end
#     #End of original create method before Turso integration

#     def create
#     # 1️⃣ Build local object to validate (NOT saved yet)
#     @user = User.new(user_params)

#     # 2️⃣ Run local Rails validations (presence, email format, password rules, uniqueness etc.)
#     unless @user.valid?
#       return render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
#     end

#     # 3️⃣ Remote insert into Turso (master DB)
#     sql = <<~SQL
#       INSERT INTO users (first_name, last_name, email, password_digest, created_at, updated_at)
#       VALUES (?, ?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
#     SQL

#     begin
#       # TursoClient.run(sql, [param1, param2...])
#       TursoClient.run(sql, [
#         @user.first_name,
#         @user.last_name,
#         @user.email,
#         @user.password_digest
#       ])
#     rescue => e
#       Rails.logger.error "Failed to push User to Turso: #{e.message}"

#       return render json: { error: "Failed to create user in remote database" },
#                      status: 500
#     end

#     # 4️⃣ Save locally ONLY if remote insert succeeded
#     @user.save(validate: false)

#     # 5️⃣ Auto-login
#     session[:user_id] = @user.id

#     render json: { message: "User created successfully" }, status: :created
#   end

#   private

#   def user_params
#     params.require(:user).permit(
#       :first_name,
#       :last_name,
#       :email,
#       :password,
#       :password_confirmation
#     )
#   end
            
# end

# class UsersController < ApplicationController
#   skip_before_action :authenticate_request, only: [:create]  # allow signup

#   def create
#     @user = User.new(user_params)
#     unless @user.valid?
#       return render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
#     end

#     sql = <<~SQL
#       INSERT INTO users (first_name, last_name, email, password_digest, created_at, updated_at)
#       VALUES (?, ?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
#     SQL

#     begin
#       TursoClient.run(sql, [
#         @user.first_name,
#         @user.last_name,
#         @user.email,
#         @user.password_digest
#       ])
#     rescue => e
#       Rails.logger.error "Failed to push User to Turso: #{e.message}"
#       return render json: { error: "Failed to create user in remote database" }, status: 500
#     end

#     @user.save(validate: false)

#     token = JwtService.encode({user_id: @user.id})
#     render json: { message: "User created", token:, user: @user.as_json(only: [:id, :first_name, :last_name, :email]) }, status: :created
#   end

#   private

#   def user_params
#     params.require(:user).permit(:first_name, :last_name, :email, :password, :password_confirmation)
#   end
# end

class UsersController < ApplicationController
  skip_before_action :authenticate_request, only: [:create]  # allow signup
# Original create method before Turso integration modified for Supabase
    def create
        user = User.new(user_params)
        if user.save #validations are implicitly run here
            token = JwtService.encode({user_id: user.id}) #Use an instance @user.id variable only if you need it elsewhere otherwise use a local variable - OTHERWISE U RUN INTO NoMethodError (undefined method 'id' for nil):
            render json: { message: 'User created successfully', token:, user: user.as_json(only: [:id, :first_name, :last_name, :email]) }, status: :created
        else
            render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
    end

    private

    def user_params
        params.require(:user).permit(:first_name, :last_name, :email, :password, :password_confirmation)
    end
#     #End of original create method before Turso integration modified for Supabase

end


