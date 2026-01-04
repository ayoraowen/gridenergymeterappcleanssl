# class BehaviorsController < ApplicationController
# # Original methods before Turso integration  
#   # # GET /behaviors
#   # def index
#   #   behaviors = Behavior.all
#   #   render json: behaviors, include: [:meter, :user] , status: :ok
#   # end

#   # # GET /behaviors/1
#   # def show
#   #   behavior = Behavior.find(params[:id])
#   #   if behavior 
#   #     render json: behavior, include: [:meter, :user], status: :ok
#   #   else
#   #     render json: { error: 'Behavior not found' }, status: :not_found
#   #   end
#   # end

#   # # GET /behaviors/new
#   # def new
   
#   # end

#   # # GET /behaviors/1/edit
#   # def edit
#   # end

#   # def current_user
#   #   Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
#   #   @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
#   # end

#   # # POST /behaviors
#   # def create
    
#   #       behavior = current_user.behaviors.new(behavior_params)
#   #       if behavior.save
#   #           render json: behavior, status: :created
#   #       else
#   #           render json: { errors: behavior.errors.full_messages }, status: :unprocessable_entity
#   #       end
    
#   # end

#   # # PATCH/PUT /behaviors/1
#   # def update
#   #   if @behavior.update(behavior_params)
#   #     redirect_to @behavior, notice: 'Behavior was successfully updated.'
#   #   else
#   #     render :edit
#   #   end
#   # end

#   # # DELETE /behaviors/1
#   # def destroy
#   #   @behavior.destroy
#   #   redirect_to behaviors_url, notice: 'Behavior was successfully destroyed.'
#   # end

#   # private

#   # # Use callbacks to share common setup or constraints between actions.
#   # # def set_behavior
#   # #   @behavior = Behavior.find(params[:id])
#   # # end

#   # # Only allow a list of trusted parameters through.
#   # def behavior_params
#   #   params.require(:behavior).permit(:title, :description, :reported_by, :meter_id, symptoms: [], solutions: [])#discovered that the order of .permit parameters is specific, it seems you cannot put a non-array parameter after an array parameter eg. putting :meter_id after solutions: [] caused a syntax error [unexpected ')'; expected a value in the hash literal|     ^ expected a `=>` between the hash key and value]
#   # end

# # End of Original methods before Turso integration

# #The below implementation upon testing I realized doesnt nest user and meter object to behavior because include: [:meter, :user] are only recognised by ActiveRecord but we are not using Active Record 
# # GET /behaviors
#   # def index
#   #   behaviors = fetch_behaviors_from_turso
#   #   render json: behaviors.sort_by { |b| b[:title].downcase }, include: [:meter, :user], status: :ok
#   # end

#   # # GET /behaviors/1
#   # def show
#   #   behavior = fetch_behavior_from_turso(params[:id])
#   #   if behavior
#   #     render json: behavior, include: [:meter, :user], status: :ok
#   #   else
#   #     render json: { error: 'Behavior not found' }, status: :not_found
#   #   end
#   # end

#   # # POST /behaviors
#   # def create
#   #   b_params = behavior_params.dup
#   #   b_params[:symptoms] = (b_params[:symptoms] || []).to_json
#   #   b_params[:solutions] = (b_params[:solutions] || []).to_json

#   #   sql = <<~SQL
#   #     INSERT INTO behaviors (title, description, reported_by, meter_id, symptoms, solutions, user_id, created_at, updated_at)
#   #     VALUES (?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
#   #   SQL

#   #   begin
#   #     TursoClient.run(sql, [
#   #       b_params[:title],
#   #       b_params[:description],
#   #       b_params[:reported_by],
#   #       b_params[:meter_id],
#   #       b_params[:symptoms],
#   #       b_params[:solutions],
#   #       current_user.id
#   #     ])
#   #   rescue => e
#   #     Rails.logger.error "Failed to push Behavior to Turso: #{e.message}"
#   #     return render json: { error: "Failed to create behavior in remote database" }, status: 500
#   #   end

#   #   # Save locally only if Turso insert succeeded
#   #   behavior = current_user.behaviors.new(behavior_params)
#   #   behavior.save(validate: false)

#   #   render json: behavior, status: :created
#   # end

#   # private

#   # def current_user
#   #   @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
#   # end

#   # # Strong params
#   # def behavior_params
#   #   params.require(:behavior).permit(:title, :description, :reported_by, :meter_id, symptoms: [], solutions: [])
#   # end

#   # # Fetch all behaviors from Turso
#   # def fetch_behaviors_from_turso
#   #   sql = "SELECT * FROM behaviors"
#   #   fetch_from_turso(sql)
#   # end

#   # # Fetch single behavior from Turso
#   def fetch_behavior_from_turso(id)
#     sql = "SELECT * FROM behaviors WHERE id = ? LIMIT 1"
#     fetch_from_turso(sql, [id]).first
#   end

#   # # Generalized Turso fetch helper
#   # def fetch_from_turso(sql, params = [])
#   #   begin
#   #     result = TursoClient.run(sql, params)
#   #     rows = result.dig("results", 0, "response", "result", "rows") || []
#   #     cols_info = result.dig("results", 0, "response", "result", "cols") || []

#   #     rows.map do |r|
#   #       behavior_hash = {}
#   #       r.each_with_index do |col, idx|
#   #         col_name = cols_info[idx]["name"].to_sym
#   #         behavior_hash[col_name] = col["value"]
#   #       end

#   #       # Deserialize arrays
#   #       behavior_hash[:symptoms] = JSON.parse(behavior_hash[:symptoms] || "[]") rescue []
#   #       behavior_hash[:solutions] = JSON.parse(behavior_hash[:solutions] || "[]") rescue []

#   #       behavior_hash
#   #     end
#   #   rescue => e
#   #     Rails.logger.error "Turso fetch behaviors failed: #{e.message}"
#   #     []
#   #   end
#   # end

# # GET /behaviors
#   def index
#     behaviors = fetch_behaviors_with_associations
#     render json: behaviors.sort_by { |b| b[:title].downcase }, status: :ok
#   end

#   # GET /behaviors/1
#   def show
#     behavior = fetch_behavior_from_turso(params[:id])
#     if behavior
#       # Attach associated user & meter
#       user = fetch_users_from_turso([behavior[:user_id]]).first
#       meter = fetch_meters_from_turso([behavior[:meter_id]]).first
#       behavior[:user] = user
#       behavior[:meter] = meter

#       render json: behavior, status: :ok
#     else
#       render json: { error: 'Behavior not found' }, status: :not_found
#     end
#   end

#   # POST /behaviors
#   def create
#     b_params = behavior_params.dup
#     b_params[:symptoms] = (b_params[:symptoms] || []).to_json
#     b_params[:solutions] = (b_params[:solutions] || []).to_json

#     sql = <<~SQL
#       INSERT INTO behaviors (title, description, reported_by, meter_id, symptoms, solutions, user_id, created_at, updated_at)
#       VALUES (?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
#     SQL

#     begin
#       TursoClient.run(sql, [
#         b_params[:title],
#         b_params[:description],
#         b_params[:reported_by],
#         b_params[:meter_id],
#         b_params[:symptoms],
#         b_params[:solutions],
#         current_user.id
#       ])
#     rescue => e
#       Rails.logger.error "Failed to push Behavior to Turso: #{e.message}"
#       return render json: { error: "Failed to create behavior in remote database" }, status: 500
#     end

#     # Save locally only if Turso insert succeeded
#     behavior = current_user.behaviors.new(behavior_params)
#     behavior.save(validate: false)

#     render json: behavior, status: :created
#   end

#   def update
#   behavior = fetch_behavior_from_turso(params[:id])
#   return render json: { error: "Behavior not found" }, status: :not_found unless behavior

#   # Prepare update params
#   b_params = behavior_params.dup
#   b_params[:symptoms] = (b_params[:symptoms] || []).to_json
#   b_params[:solutions] = (b_params[:solutions] || []).to_json

#   sql = <<~SQL
#     UPDATE behaviors
#     SET title = ?, description = ?, reported_by = ?, meter_id = ?, 
#         symptoms = ?, solutions = ?, updated_at = CURRENT_TIMESTAMP
#     WHERE id = ?
#   SQL

#   begin
#     TursoClient.run(sql, [
#       b_params[:title],
#       b_params[:description],
#       b_params[:reported_by],
#       b_params[:meter_id],
#       b_params[:symptoms],#.to_json,
#       b_params[:solutions],#//.to_json,
#       params[:id]
#     ])
#   rescue => e
#     Rails.logger.error "Failed to update Behavior in Turso: #{e.message}"
#     return render json: { error: "Failed to update behavior in remote DB" }, status: 500
#   end

#   # Mirror update locally (no validation)
#   local_behavior = Behavior.find_by(id: params[:id])
#   if local_behavior
#     local_behavior.update_columns(
#       title: params[:title],
#     description: params[:description],
#     reported_by: params[:reported_by],
#     meter_id: params[:meter_id],
#     symptoms: params[:symptoms].to_json,
#     solutions: params[:solutions].to_json   
#     )
#   end

#   # Fetch fresh updated version from Turso
#   updated = fetch_behavior_from_turso(params[:id])

#   # Attach associations
#   updated[:user] = fetch_users_from_turso([updated[:user_id]]).first
#   updated[:meter] = fetch_meters_from_turso([updated[:meter_id]]).first

#   render json: updated, status: :ok
# end


#   private

#   # Current logged-in user
#   def current_user
#     @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
#   end

#   # Strong params
#   def behavior_params
#     params.require(:behavior).permit(:title, :description, :reported_by, :meter_id, symptoms: [], solutions: [])
#   end

#   # --- Fetch helpers ---
  
#   # Fetch all behaviors and attach associated user & meter
#   def fetch_behaviors_with_associations
#     behaviors = fetch_behaviors_from_turso

#     user_ids = behaviors.map { |b| b[:user_id] }.compact.uniq
#     meter_ids = behaviors.map { |b| b[:meter_id] }.compact.uniq

#     users = fetch_users_from_turso(user_ids).index_by { |u| u[:id] }
#     meters = fetch_meters_from_turso(meter_ids).index_by { |m| m[:id] }

#     # Merge nested objects
#     behaviors.each do |b|
#       b[:user] = users[b[:user_id]]
#       b[:meter] = meters[b[:meter_id]]
#     end

#     behaviors
#   end

#   # Fetch behaviors from Turso
#   def fetch_behaviors_from_turso
#     sql = "SELECT * FROM behaviors"
#     fetch_from_turso(sql)
#   end

#   # Fetch users in bulk from Turso
#   def fetch_users_from_turso(ids)
#     return [] if ids.empty?
#     placeholders = ids.map { "?" }.join(", ")
#     sql = "SELECT * FROM users WHERE id IN (#{placeholders})"
#     fetch_from_turso(sql, ids)
#   end

#   # Fetch meters in bulk from Turso
#   def fetch_meters_from_turso(ids)
#     return [] if ids.empty?
#     placeholders = ids.map { "?" }.join(", ")
#     sql = "SELECT * FROM meters WHERE id IN (#{placeholders})"
#     fetch_from_turso(sql, ids)
#   end

#   # Generic fetch helper from Turso
#   def fetch_from_turso(sql, params = [])
#     begin
#       result = TursoClient.run(sql, params)
#       rows = result.dig("results", 0, "response", "result", "rows") || []
#       cols_info = result.dig("results", 0, "response", "result", "cols") || []

#       rows.map do |r|
#         hash = {}
#         r.each_with_index do |col, idx|
#           col_name = cols_info[idx]["name"].to_sym
#           hash[col_name] = col["value"]
#         end
#         # Deserialize JSON arrays
#         hash[:symptoms] = JSON.parse(hash[:symptoms] || "[]") rescue []
#         hash[:solutions] = JSON.parse(hash[:solutions] || "[]") rescue []
#         hash
#       end
#     rescue => e
#       Rails.logger.error "Turso fetch failed: #{e.message}"
#       []
#     end
#   end


# end

#THE FOLLOWING IS THE REFACTORED BEHAVIORS CONTROLLER TO WORK WITH THE REFACTORED JWT PAYLOAD IN APPLICATION CONTROLLER

# class BehaviorsController < ApplicationController
#   before_action :authenticate_request

#   # GET /behaviors
#   def index
#     behaviors = fetch_behaviors_with_associations
#     render json: behaviors.sort_by { |b| b[:title].downcase }, status: :ok
#   end

#   # GET /behaviors/:id
#   def show
#     behavior = fetch_behavior_from_turso(params[:id])
#     return render json: { error: 'Behavior not found' }, status: :not_found unless behavior

#     behavior[:user]  = fetch_users_from_turso([behavior[:user_id]]).first
#     behavior[:meter] = fetch_meters_from_turso([behavior[:meter_id]]).first

#     render json: behavior, status: :ok
#   end

#   # POST /behaviors
#   def create
#     b_params = behavior_params.dup
#     b_params[:symptoms] = (b_params[:symptoms] || []).to_json
#     b_params[:solutions] = (b_params[:solutions] || []).to_json

#     sql = <<~SQL
#       INSERT INTO behaviors (title, description, reported_by, meter_id,
#         symptoms, solutions, user_id, created_at, updated_at)
#       VALUES (?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
#     SQL

#     begin
#       TursoClient.run(sql, [
#         b_params[:title],
#         b_params[:description],
#         b_params[:reported_by],
#         b_params[:meter_id],
#         b_params[:symptoms],
#         b_params[:solutions],
#         current_user.id
#       ])
#     rescue => e
#       Rails.logger.error "Failed to push Behavior to Turso: #{e.message}"
#       return render json: { error: "Failed to create behavior in remote database" }, status: 500
#     end

#     # Mirror locally
#     behavior = current_user.behaviors.new(behavior_params)
#     behavior.save(validate: false)

#     render json: behavior, status: :created
#   end

#   # PUT/PATCH /behaviors/:id
#   def update
#     behavior = fetch_behavior_from_turso(params[:id])
#     return render json: { error: "Behavior not found" }, status: :not_found unless behavior

#     # 🔍 DEBUG LOGGING — check values coming from Turso and JWT
#   Rails.logger.info "==== OWNERSHIP CHECK ===="
#   Rails.logger.info "Behavior user_id (from Turso): #{behavior[:user_id].inspect}"
#   Rails.logger.info "Current user id (from JWT):    #{current_user.id.inspect}"
#   Rails.logger.info "=========================="



#     # Enforce ownership
#     if behavior[:user_id].to_i != current_user.id
#       return render json: { error: "Not authorized" }, status: :forbidden
#     end

#     b_params = behavior_params.dup
#     b_params[:symptoms]  = (b_params[:symptoms]  || []).to_json
#     b_params[:solutions] = (b_params[:solutions] || []).to_json

#     sql = <<~SQL
#       UPDATE behaviors
#       SET title = ?, description = ?, reported_by = ?, meter_id = ?,
#           symptoms = ?, solutions = ?, updated_at = CURRENT_TIMESTAMP
#       WHERE id = ?
#     SQL

#     begin
#       TursoClient.run(sql, [
#         b_params[:title],
#         b_params[:description],
#         b_params[:reported_by],
#         b_params[:meter_id],
#         b_params[:symptoms],
#         b_params[:solutions],
#         params[:id]
#       ])
#     rescue => e
#       Rails.logger.error "Failed to update Behavior: #{e.message}"
#       return render json: { error: "Failed to update behavior in remote DB" }, status: 500
#     end

#     # Mirror local DB
#     local = Behavior.find_by(id: params[:id])
#     if local
#       local.update_columns(
#         title: params[:title],
#         description: params[:description],
#         reported_by: params[:reported_by],
#         meter_id: params[:meter_id],
#         symptoms: params[:symptoms].to_json,
#         solutions: params[:solutions].to_json
#       )
#     end

#     updated = fetch_behavior_from_turso(params[:id])
#     updated[:user]  = fetch_users_from_turso([updated[:user_id]]).first
#     updated[:meter] = fetch_meters_from_turso([updated[:meter_id]]).first

#     render json: updated, status: :ok
#   end

#   private

#   # ---------------------- JWT AUTH ----------------------NOT NEEDED AS ITS HANDLED IN APPLICATION CONTROLLER NOW

#   # def authenticate_request
#   #   header = request.headers["Authorization"]

#   #   return render json: { error: "Missing token" }, status: :unauthorized unless header

#   #   token = header.split(" ").last

#   #   begin
#   #     decoded = JwtService.decode(token)
#   #     @current_user = User.find(decoded[:user_id])
#   #   rescue => e
#   #     Rails.logger.error "JWT decode failed: #{e.message}"
#   #     return render json: { error: "Invalid or expired token" }, status: :unauthorized
#   #   end
#   # end

#   # ----------------------- PARAMS -----------------------

#   def behavior_params
#     params.require(:behavior).permit(:title, :description, :reported_by, :meter_id, symptoms: [], solutions: [])
#   end

#   # ------------------- TURSO HELPERS --------------------

#   def fetch_behaviors_with_associations
#     behaviors = fetch_behaviors_from_turso

#     user_ids  = behaviors.map { |b| b[:user_id] }.compact.uniq
#     meter_ids = behaviors.map { |b| b[:meter_id] }.compact.uniq

#     users  = fetch_users_from_turso(user_ids).index_by  { |u| u[:id] }
#     meters = fetch_meters_from_turso(meter_ids).index_by { |m| m[:id] }

#     behaviors.each do |b|
#       b[:user]  = users[b[:user_id]]
#       b[:meter] = meters[b[:meter_id]]
#     end

#     behaviors
#   end

#   def fetch_behaviors_from_turso
#     sql = "SELECT * FROM behaviors"
#     fetch_from_turso(sql)
#   end

#   def fetch_behavior_from_turso(id)
#     sql = "SELECT * FROM behaviors WHERE id = ? LIMIT 1"
#     fetch_from_turso(sql, [id]).first
#   end

#   def fetch_users_from_turso(ids)
#     return [] if ids.empty?
#     placeholders = ids.map { "?" }.join(", ")
#     sql = "SELECT * FROM users WHERE id IN (#{placeholders})"
#     fetch_from_turso(sql, ids)
#   end

#   def fetch_meters_from_turso(ids)
#     return [] if ids.empty?
#     placeholders = ids.map { "?" }.join(", ")
#     sql = "SELECT * FROM meters WHERE id IN (#{placeholders})"
#     fetch_from_turso(sql, ids)
#   end

#   def fetch_from_turso(sql, params = [])
#     begin
#       result = TursoClient.run(sql, params)
#       rows = result.dig("results", 0, "response", "result", "rows") || []
#       cols = result.dig("results", 0, "response", "result", "cols") || []

#       rows.map do |row|
#         obj = {}
#         row.each_with_index do |col, i|
#           obj[cols[i]["name"].to_sym] = col["value"]
#         end

#         obj[:symptoms]  = JSON.parse(obj[:symptoms] || "[]") rescue []
#         obj[:solutions] = JSON.parse(obj[:solutions] || "[]") rescue []

#         obj
#       end
#     rescue => e
#       Rails.logger.error "Turso fetch failed: #{e.message}"
#       []
#     end
#   end
# end


class BehaviorsController < ApplicationController
    skip_before_action :authenticate_request, only: [:index, :show]
  # before_action :authenticate_request
# # Original methods before Turso integration modified for Supabase
  # GET /behaviors
  def index
    behaviors = Behavior.all
    render json: behaviors, include: [:meter, :user] , status: :ok
  end

  # GET /behaviors/1
  def show
    behavior = Behavior.find(params[:id])
    if behavior 
      render json: behavior, include: [:meter, :user], status: :ok
    else
      render json: { error: 'Behavior not found' }, status: :not_found
    end
  end

  # GET /behaviors/new
  def new
   
  end

  # GET /behaviors/1/edit
  def edit
  end

  # def current_user
  #   Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
  #   @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  # end #THIS METHOD WAS CAUSING THE ERROR [undefined method `id' for nil:NilClass] IN behaviors CONTROLLER, SO I AM COMMENTING IT OUT. Ruby uses the closest method definition. This override method replaces the JWT-based one defined in application controller

  # POST /behaviors
  def create
    
        behavior = current_user.behaviors.new(behavior_params)
        if behavior.save
            render json: behavior, status: :created
        else
            render json: { errors: behavior.errors.full_messages }, status: :unprocessable_entity
        end
    
  end

  # PATCH/PUT /behaviors/1
  def update
    # if @behavior.update(behavior_params)
    #   redirect_to @behavior, notice: 'Behavior was successfully updated.'
    # else
    #   render :edit
    # end
    behavior = Behavior.find(params[:id])
    # if behavior.update(behavior_params)
    #   render json: behavior, status: :ok
    # else
    #   render json: { errors: behavior.errors.full_messages }, status: :unprocessable_entity
    # end
    if behavior
      if behavior.update(behavior_params)
        render json: behavior, status: :ok
      else
        render json: { errors: behavior.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Behavior not found' }, status: :not_found
    end

  end

  # DELETE /behaviors/1
  def destroy
    @behavior.destroy
    redirect_to behaviors_url, notice: 'Behavior was successfully destroyed.'
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  # def set_behavior
  #   @behavior = Behavior.find(params[:id])
  # end

  # Only allow a list of trusted parameters through.
  def behavior_params
    params.require(:behavior).permit(:title, :description, :reported_by, :meter_id, symptoms: [], solutions: [])#discovered that the order of .permit parameters is specific, it seems you cannot put a non-array parameter after an array parameter eg. putting :meter_id after solutions: [] caused a syntax error [unexpected ')'; expected a value in the hash literal|     ^ expected a `=>` between the hash key and value]
  end

# # End of Original methods before Turso integration modified for Supabase

end
