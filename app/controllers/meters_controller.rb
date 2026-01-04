# class MetersController < ApplicationController
    
#     # def current_user
#     #     Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
#     #     @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
#     # end

#     # def create
        
#     #     meter = current_user.meters.new(meter_params)
#     #     if meter.save
#     #         render json: meter, status: :created
#     #     else
#     #         render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
#     #     end
#     # end

#     # def index
#     #     meters = Meter.all
#     #     render json: meters, status: :ok
#     # end

    

#     # def meter_params
#     #     params.require(:meter).permit(:brand, :model, :connection_type, features: [])
#     # end

#      # --- Action: POST /meters ---
#   # Prevent duplicate brand+model+connection_type entries per user
# # --- Helper: get current_user ---
#   #   def current_user
#   #       Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
#   #       @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
#   #   end
#   # def create
#   #   existing_meter = current_user.meters.find_by(
#   #     brand: meter_params[:brand],
#   #     model: meter_params[:model],
#   #     connection_type: meter_params[:connection_type]
#   #   )

#   #   if existing_meter
#   #     render json: { error: "Meter with the same brand, model, and connection type already exists." }, status: :unprocessable_entity
#   #     return
#   #   end

#   #   meter = current_user.meters.new(meter_params)

#   #   if meter.save
#   #     render json: meter, status: :created
#   #   else
#   #     render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
#   #   end
#   # end

#   # def index
#   #       meters = Meter.all
#   #       render json: meters, status: :ok
#   #   end
#   # private

#   # def meter_params
#   #   params.require(:meter).permit(:brand, :model, :connection_type, features: [])
#   # end

# # Original methods before Turso integration
#   # def current_user
#   #   Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
#   #   @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
#   # end

#   # def create
#   #   # Normalize the input before checking
#   #   brand = meter_params[:brand].to_s.strip.downcase
#   #   model = meter_params[:model].to_s.strip.downcase
#   #   connection_type = meter_params[:connection_type].to_s.strip.downcase
#   #   year = meter_params[:year_of_manufacture].to_s.strip.presence #to normalize it like the other fields (e.g. ensure it’s a number (BEING HANDLED IN MODEL VALIDATION) or strip spaces)

#   #   # Global check (not scoped to current_user)
#   #   existing_meter = Meter.find_by(
#   #     brand: brand,
#   #     model: model,
#   #     connection_type: connection_type,
#   #     year_of_manufacture: year
#   #   )

#   #   if existing_meter
#   #     render json: {
#   #       error: "Meter with the same brand, model, and connection type already exists in the system."
#   #     }, status: :unprocessable_entity
#   #     return
#   #   end

#   #   meter = current_user.meters.new(meter_params)

#   #   if meter.save
#   #     render json: meter, status: :created
#   #   else
#   #     render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
#   #   end
#   # end

#   # def index
#   #   meters = Meter.all.sort_by { |m| [m.brand.downcase, m.model.downcase, m.connection_type.downcase] }
#   #   render json: meters, status: :ok
#   # end

#   # # GET /meters/1
#   # def show
#   #   meter = Meter.find_by(id: params[:id])
#   #   if meter
#   #     render json: meter, status: :ok
#   #   else
#   #     render json: { error: "Meter not found." }, status: :not_found
#   #   end
#   # end

#   # def update
#   #   meter = Meter.find_by(id: params[:id])
#   #   if meter
#   #     if meter.update(meter_params)
#   #       render json: meter, status: :ok
#   #     else
#   #       render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
#   #     end
#   #   else
#   #     render json: { error: "Meter not found." }, status: :not_found
#   #   end
#   # end

#   # private

#   # def meter_params
#   #   params.require(:meter).permit(:brand, :model, :connection_type, :year_of_manufacture, features: [])
#   # end
# #End of original methods before Turso integration

# # --------------------------
#   # GET /meters
#   # --------------------------
# skip_before_action :authenticate_request, only: [:create]

#   def index
#     # Fetch all meters from Turso
#     meters = fetch_meters_from_turso
#     render json: meters.sort_by { |m| [m[:brand].downcase, m[:model].downcase, m[:connection_type].downcase] }, status: :ok
#   end

#   # --------------------------
#   # GET /meters/:id
#   # --------------------------
#   def show
#     meter = fetch_meter_from_turso(params[:id])
#     if meter
#       render json: meter, status: :ok
#     else
#       render json: { error: "Meter not found." }, status: :not_found
#     end
#   end

#   # --------------------------
#   # POST /meters
#   # --------------------------
#   def create
#     # Build local object first
#     @meter = current_user.meters.new(meter_params)

#     # Normalize for duplicate check
#     brand  = @meter.brand.to_s.strip.downcase
#     model  = @meter.model.to_s.strip.downcase
#     conn   = @meter.connection_type.to_s.strip.downcase
#     year   = @meter.year_of_manufacture.to_s.strip.presence

#     # Local validations
#     unless @meter.valid?
#       return render json: { errors: @meter.errors.full_messages }, status: :unprocessable_entity
#     end

#     # -------------------
#     # Check duplicates on remote Turso DB
#     # -------------------
#     if turso_meter_exists?(brand, model, conn, year)
#       return render json: { error: "Meter with same brand, model, connection type, and year already exists." }, status: :unprocessable_entity
#     end

#     # -------------------
#     # Insert into Turso (master)
#     # -------------------
#     sql = <<~SQL
#       INSERT INTO meters
#         (user_id, brand, model, connection_type, year_of_manufacture, features, created_at, updated_at)
#       VALUES (?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
#     SQL

#     begin
#       TursoClient.run(sql, [
#         current_user.id,
#         @meter.brand,
#         @meter.model,
#         @meter.connection_type,
#         @meter.year_of_manufacture,
#         @meter.features.to_json
#       ])
#     rescue => e
#       Rails.logger.error "Failed to push Meter to Turso: #{e.message}"
#       return render json: { error: "Failed to create meter in remote database" }, status: 500
#     end

#     # -------------------
#     # Save locally ONLY if remote insert succeeded
#     # -------------------
#     @meter.save(validate: false)
#     render json: @meter, status: :created
#   end

#   # --------------------------
#   # PATCH/PUT /meters/:id - to deprecate because we want to implement checking master remote Turso db first in the find_by 
#   # --------------------------
#   # def update
#   #   meter = Meter.find_by(id: params[:id])
#   #   unless meter
#   #     return render json: { error: "Meter not found." }, status: :not_found
#   #   end

#   #   meter.assign_attributes(meter_params)
#   #   unless meter.valid?
#   #     return render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
#   #   end

#   #   # Update remote Turso first
#   #   sql = <<~SQL
#   #     UPDATE meters
#   #     SET brand = ?, model = ?, connection_type = ?, year_of_manufacture = ?, features = ?, updated_at = CURRENT_TIMESTAMP
#   #     WHERE id = ?
#   #   SQL
#   #   begin
#   #     TursoClient.run(sql, [
#   #       meter.brand,
#   #       meter.model,
#   #       meter.connection_type,
#   #       meter.year_of_manufacture,
#   #       meter.features.to_json,
#   #       meter.id
#   #     ])
#   #   rescue => e
#   #     Rails.logger.error "Failed to update Meter on Turso: #{e.message}"
#   #     return render json: { error: "Failed to update meter in remote database" }, status: 500
#   #   end

#   #   meter.save(validate: false)
#   #   render json: meter, status: :ok
#   # end

#   def update
#   # 1. Fetch from Turso first
#   remote_meter = fetch_meter_from_turso(params[:id])
#   return render json: { error: "Meter not found" }, status: :not_found unless remote_meter

#   # 2. Load into local model for validation
#   meter = Meter.find_or_initialize_by(id: remote_meter["id"])
#   # meter.assign_attributes(meter_params)
#   meter.assign_attributes(remote_meter) # ensures user_id is set
#   meter.assign_attributes(meter_params) # override with new attributes

#   # 3. Validate locally
#   unless meter.valid?
#     return render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
#   end

#   # 4. Update Turso first
#   sql = <<~SQL
#     UPDATE meters
#       SET brand = ?, model = ?, connection_type = ?, year_of_manufacture = ?, 
#           features = ?, updated_at = CURRENT_TIMESTAMP
#     WHERE id = ?
#   SQL

#   begin
#     TursoClient.run(sql, [
#       meter.brand,
#       meter.model,
#       meter.connection_type,
#       meter.year_of_manufacture,
#       meter.features.to_json,
#       meter.id
#     ])
#   rescue => e
#     Rails.logger.error "Failed to update Turso: #{e.message}"
#     return render json: { error: "Failed to update meter in remote database" }, status: 500
#   end

#   # 5. Update local DB (no validations)
#   meter.update_columns(meter_params.to_h)

#   # 6. Return final result
#   render json: meter, status: :ok
# end


#   private

#   def meter_params
#     params.require(:meter).permit(:brand, :model, :connection_type, :year_of_manufacture, features: [])
#   end

#   # --------------------------
#   # Helpers: Turso queries
#   # --------------------------
#   def turso_meter_exists?(brand, model, connection_type, year)
#     sql = <<~SQL
#       SELECT id FROM meters
#       WHERE LOWER(brand) = ? AND LOWER(model) = ? AND LOWER(connection_type) = ? AND year_of_manufacture = ?
#       LIMIT 1
#     SQL
#     result = TursoClient.run(sql, [brand, model, connection_type, year])
#     rows = result.dig("results", 0, "response", "result", "rows")
#     rows.present? && !rows.empty?
#   rescue => e
#     Rails.logger.error "Turso duplicate check failed: #{e.message}"
#     false
#   end
# #The following is deprecated bcz it was causing [Turso fetch meters failed: unexpected token at end of stream '-11-26' at line 1 column 5] error
#   # def fetch_meters_from_turso
#   #   sql = "SELECT * FROM meters"
#   #   result = TursoClient.run(sql)
#   #   rows = result.dig("results", 0, "response", "result", "rows") || []
#   #   rows.map do |r|
#   #     cols = r.map { |c| c["value"] }
#   #     {
#   #       id: cols[0].to_i,
#   #       user_id: cols[1].to_i,
#   #       brand: cols[2],
#   #       model: cols[3],
#   #       connection_type: cols[4],
#   #       year_of_manufacture: cols[5],
#   #       features: JSON.parse(cols[6] || "[]"),
#   #       created_at: cols[7],
#   #       updated_at: cols[8]
#   #     }
#   #   end
#   # rescue => e
#   #   Rails.logger.error "Turso fetch meters failed: #{e.message}"
#   #   []
#   # end

#   # def fetch_meter_from_turso(id)
#   #   sql = "SELECT * FROM meters WHERE id = ? LIMIT 1"
#   #   result = TursoClient.run(sql, [id])
#   #   row = result.dig("results", 0, "response", "result", "rows")&.first
#   #   return nil unless row

#   #   cols = row.map { |c| c["value"] }
#   #   {
#   #     id: cols[0].to_i,
#   #     user_id: cols[1].to_i,
#   #     brand: cols[2],
#   #     model: cols[3],
#   #     connection_type: cols[4],
#   #     year_of_manufacture: cols[5],
#   #     features: JSON.parse(cols[6] || "[]"),
#   #     created_at: cols[7],
#   #     updated_at: cols[8]
#   #   }
#   # rescue => e
#   #   Rails.logger.error "Turso fetch meter failed: #{e.message}"
#   #   nil
#   # end
#   #End of The following is deprecated bcz it was causing [Turso fetch meters failed: unexpected token at end of stream '-11-26' at line 1 column 5] error

#   # Robust fetch all meters from Turso
#   def fetch_meters_from_turso
#     sql = "SELECT * FROM meters"
#     begin
#       result = TursoClient.run(sql)
#       rows = result.dig("results", 0, "response", "result", "rows") || []
#       cols_info = result.dig("results", 0, "response", "result", "cols") || []

#       rows.map do |r|
#         meter_hash = {}
#         r.each_with_index do |col, idx|
#           col_name = cols_info[idx]["name"].to_sym
#           meter_hash[col_name] = col["value"]
#         end

#         # parse features safely
#         meter_hash[:features] = JSON.parse(meter_hash[:features] || "[]") rescue []
#         meter_hash
#       end
#     rescue => e
#       Rails.logger.error "Turso fetch meters failed: #{e.message}"
#       []
#     end
#   end

#   # Fetch single meter from Turso
#   def fetch_meter_from_turso(id)
#     sql = "SELECT * FROM meters WHERE id = ? LIMIT 1"
#     begin
#       result = TursoClient.run(sql, [id])
#       row = result.dig("results", 0, "response", "result", "rows")&.first
#       return nil unless row

#       cols_info = result.dig("results", 0, "response", "result", "cols") || []
#       meter_hash = {}
#       row.each_with_index do |col, idx|
#         col_name = cols_info[idx]["name"].to_sym
#         meter_hash[col_name] = col["value"]
#       end

#       meter_hash[:features] = JSON.parse(meter_hash[:features] || "[]") rescue []
#       meter_hash
#     rescue => e
#       Rails.logger.error "Turso fetch meter failed: #{e.message}"
#       nil
#     end
#   end

#   # --------------------------
#   # Current user mirror (local SQLite)
#   # --------------------------
#   def current_user
#     return @current_user if defined?(@current_user) && @current_user

#     if payload[:user_id]
#       # Try local DB first
#       @current_user = User.find_by(id: payload[:user_id])
#       return @current_user if @current_user

#       # fallback: fetch from remote Turso
#       remote_user = fetch_user_from_turso_by_id(payload[:user_id])
#       @current_user = mirror_local_user(remote_user) if remote_user
#     end
#   end

#   def fetch_user_from_turso_by_id(user_id)
#     sql = "SELECT id, first_name, last_name, email FROM users WHERE id = ? LIMIT 1"
#     result = TursoClient.run(sql, [user_id])
#     row = result.dig("results", 0, "response", "result", "rows")&.first
#     return nil unless row

#     {
#       id: row[0].to_i,
#       first_name: row[1],
#       last_name: row[2],
#       email: row[3]
#     }
#   rescue => e
#     Rails.logger.error "Turso fetch user by id failed: #{e.message}"
#     nil
#   end

#   def mirror_local_user(user_hash)
#     return unless user_hash
#     user = User.find_or_initialize_by(id: user_hash[:id])
#     user.assign_attributes(user_hash)
#     user.save(validate: false)
#     user
#   end


# end

#THE FOLLOWING IS THE REFACTORED METERS CONTROLLER TO WORK WITH THE REFACTORED JWT PAYLOAD IN APPLICATION CONTROLLER

# class MetersController < ApplicationController
#   skip_before_action :authenticate_request, only: [:index, :show]

#   # --------------------------
#   # GET /meters
#   # --------------------------
#   def index
#     meters = fetch_meters_from_turso
#     sorted = meters.sort_by { |m| [m[:brand].downcase, m[:model].downcase, m[:connection_type].downcase] }
#     render json: sorted, status: :ok
#   end

#   # --------------------------
#   # GET /meters/:id
#   # --------------------------
#   def show
#     meter = fetch_meter_from_turso(params[:id])
#     return render json: { error: "Meter not found." }, status: :not_found unless meter

#     render json: meter, status: :ok
#   end

#   # --------------------------
#   # POST /meters
#   # --------------------------
#   def create
#     meter = Meter.new(meter_params.merge(user_id: current_user.id))

#     # Validate locally first
#     return render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity unless meter.valid?

#     # Prepare normalized values
#     brand = meter.brand.strip#.downcase
#     model = meter.model.strip#.downcase
#     conn  = meter.connection_type.strip#.downcase
#     year  = meter.year_of_manufacture.to_s.strip.presence
#     # meter_type_code= meter.meter_type_code.strip#.downcase #u cannot .strip an optional field that may be nil
#     meter_type_code2 = meter.meter_type_code&.strip.presence #realising after several trials that turso db does not accept null for meter_type_code field, so making it empty string if nil

    

#     # Duplicate check on Turso
#     if turso_meter_exists?(brand, model, conn, year, meter_type_code2)
#       return render json: {
#         error: "Meter with same brand, model, connection type, and year already exists."
#       }, status: :unprocessable_entity
#     end

#     # Insert into remote master Turso DB
#     sql = <<~SQL
#       INSERT INTO meters
#         (user_id, brand, model, connection_type, year_of_manufacture, meter_type_code, features, created_at, updated_at)
#       VALUES (?, ?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
#     SQL

#     begin
#       TursoClient.run(sql, [
#         current_user.id,
#         meter.brand,#THESE SHOULD HAVE REVERTED BACK TO METER_pARAMS[:brand] IN HINDSIGHT so we dont store downcased values in turso db
#         meter.model,
#         meter.connection_type,
#         meter.year_of_manufacture,
#         # meter.meter_type_code,
#         meter_type_code2,
#         meter.features.to_json,
#       ])
#     rescue => e
#       Rails.logger.error "Failed to create meter on Turso: #{e.message}"
#       return render json: { error: "Failed to create meter in remote database" }, status: 500
#     end

#     # Save locally AFTER Turso success
#     meter.save(validate: false)

#     render json: meter, status: :created
#   end

#   # --------------------------
#   # PATCH/PUT /meters/:id
#   # --------------------------
#   def update
#     remote = fetch_meter_from_turso(params[:id])
#     return render json: { error: "Meter not found" }, status: :not_found unless remote

#     meter = Meter.find_or_initialize_by(id: remote[:id])
#     meter.assign_attributes(remote)
#     meter.assign_attributes(meter_params)

#     return render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity unless meter.valid?

#     sql = <<~SQL
#       UPDATE meters
#       SET brand = ?, model = ?, connection_type = ?, year_of_manufacture = ?, features = ?, updated_at = CURRENT_TIMESTAMP, meter_type_code = ?
#       WHERE id = ?
#     SQL

#     begin
#       TursoClient.run(sql, [
#         meter.brand,
#         meter.model,
#         meter.connection_type,
#         meter.year_of_manufacture,
#         meter.features.to_json,
#         meter.meter_type_code,
#         meter.id
#       ])
#     rescue => e
#       Rails.logger.error "Failed to update Turso: #{e.message}"
#       return render json: { error: "Failed to update meter in remote database" }, status: 500
#     end

#     # Mirror locally
#     # meter.update_columns(meter_params.to_h)
#     meter.update_columns(meter_params.to_h.merge(features: meter_params[:features].to_json))


#     render json: meter, status: :ok
#   end

#   private

#   def meter_params
#     params.require(:meter).permit(:brand, :model, :connection_type, :year_of_manufacture, :meter_type_code, features: [])
#   end

#   # -----------------------------------------------------------
#   # Turso helpers
#   # -----------------------------------------------------------

#   def turso_meter_exists?(brand, model, conn, year, meter_type_code)
#     sql = <<~SQL
#       SELECT id FROM meters
#       WHERE LOWER(brand)=? AND LOWER(model)=? AND LOWER(connection_type)=? AND year_of_manufacture=? AND LOWER(meter_type_code)=?
#       LIMIT 1
#     SQL

#     result = TursoClient.run(sql, [brand, model, conn, year, meter_type_code])
#     rows = result.dig("results", 0, "response", "result", "rows")
#     rows.present? && rows.any?
#   rescue => e
#     Rails.logger.error "Turso duplicate check failed: #{e.message}"
#     false
#   end

#   def fetch_meters_from_turso
#     sql = "SELECT * FROM meters"
#     result = TursoClient.run(sql)
#     rows = result.dig("results", 0, "response", "result", "rows") || []
#     cols = result.dig("results", 0, "response", "result", "cols") || []

#     rows.map do |row|
#       h = {}
#       row.each_with_index do |col, i|
#         h[cols[i]["name"].to_sym] = col["value"]
#       end
#       h[:features] = JSON.parse(h[:features] || "[]") rescue []
#       h
#     end
#   rescue => e
#     Rails.logger.error "Turso fetch meters failed: #{e.message}"
#     []
#   end

#   def fetch_meter_from_turso(id)
#     sql = "SELECT * FROM meters WHERE id = ? LIMIT 1"
#     result = TursoClient.run(sql, [id])
#     row = result.dig("results", 0, "response", "result", "rows")&.first
#     return nil unless row

#     cols = result.dig("results", 0, "response", "result", "cols") || []
#     h = {}
#     row.each_with_index do |col, i|
#       h[cols[i]["name"].to_sym] = col["value"]
#     end

#     h[:features] = JSON.parse(h[:features] || "[]") rescue []
#     h
#   rescue => e
#     Rails.logger.error "Turso fetch meter failed: #{e.message}"
#     nil
#   end
# end

class MetersController < ApplicationController
  skip_before_action :authenticate_request, only: [:index, :show]
# # Original methods before Turso integration modified for Supabase
  # def current_user
  #   Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
  #   @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  # end #THIS METHOD WAS CAUSING THE ERROR [undefined method `id' for nil:NilClass] IN METERS CONTROLLER, SO I AM COMMENTING IT OUT. Ruby uses the closest method definition. This override method replaces the JWT-based one defined in application controller

  def create
    # Normalize the input before checking
    brand = meter_params[:brand].to_s.strip.downcase
    model = meter_params[:model].to_s.strip.downcase
    connection_type = meter_params[:connection_type].to_s.strip.downcase
    year = meter_params[:year_of_manufacture].to_s.strip.presence #to normalize it like the other fields (e.g. ensure it’s a number (BEING HANDLED IN MODEL VALIDATION) or strip spaces)
    meter_type_code = meter_params[:meter_type_code].to_s.strip.downcase

    # Global check (not scoped to current_user)
    existing_meter = Meter.find_by(
      brand: brand,
      model: model,
      connection_type: connection_type,
      year_of_manufacture: year,
      meter_type_code: meter_type_code
    )

    if existing_meter
      render json: {
        error: "Meter with the same brand, model, and connection type already exists in the system."
      }, status: :unprocessable_entity
      return
    end

    meter = current_user.meters.new(meter_params)

    if meter.save
      render json: meter, status: :created
    else
      render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def index
    meters = Meter.all.sort_by { |m| [m.brand.downcase, m.model.downcase, m.connection_type.downcase] }
    render json: meters, status: :ok
  end

  # GET /meters/1
  def show
    meter = Meter.find_by(id: params[:id])
    if meter
      render json: meter, status: :ok
    else
      render json: { error: "Meter not found." }, status: :not_found
    end
  end

  def update
    meter = Meter.find_by(id: params[:id])
    if meter
      if meter.update(meter_params)
        render json: meter, status: :ok
      else
        render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { error: "Meter not found." }, status: :not_found
    end
  end

  private

  def meter_params
    params.require(:meter).permit(:brand, :model, :connection_type, :year_of_manufacture, :meter_type_code, features: [])
  end
# #End of original methods before Turso integration modified for Supabase
end
