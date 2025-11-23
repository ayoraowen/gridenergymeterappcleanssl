class MetersController < ApplicationController
    
    # def current_user
    #     Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
    #     @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
    # end

    # def create
        
    #     meter = current_user.meters.new(meter_params)
    #     if meter.save
    #         render json: meter, status: :created
    #     else
    #         render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
    #     end
    # end

    # def index
    #     meters = Meter.all
    #     render json: meters, status: :ok
    # end

    

    # def meter_params
    #     params.require(:meter).permit(:brand, :model, :connection_type, features: [])
    # end

     # --- Action: POST /meters ---
  # Prevent duplicate brand+model+connection_type entries per user
# --- Helper: get current_user ---
  #   def current_user
  #       Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
  #       @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  #   end
  # def create
  #   existing_meter = current_user.meters.find_by(
  #     brand: meter_params[:brand],
  #     model: meter_params[:model],
  #     connection_type: meter_params[:connection_type]
  #   )

  #   if existing_meter
  #     render json: { error: "Meter with the same brand, model, and connection type already exists." }, status: :unprocessable_entity
  #     return
  #   end

  #   meter = current_user.meters.new(meter_params)

  #   if meter.save
  #     render json: meter, status: :created
  #   else
  #     render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
  #   end
  # end

  # def index
  #       meters = Meter.all
  #       render json: meters, status: :ok
  #   end
  # private

  # def meter_params
  #   params.require(:meter).permit(:brand, :model, :connection_type, features: [])
  # end

  def current_user
    Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def create
    # Normalize the input before checking
    brand = meter_params[:brand].to_s.strip.downcase
    model = meter_params[:model].to_s.strip.downcase
    connection_type = meter_params[:connection_type].to_s.strip.downcase
    year = meter_params[:year_of_manufacture].to_s.strip.presence #to normalize it like the other fields (e.g. ensure it’s a number (BEING HANDLED IN MODEL VALIDATION) or strip spaces)

    # Global check (not scoped to current_user)
    existing_meter = Meter.find_by(
      brand: brand,
      model: model,
      connection_type: connection_type,
      year_of_manufacture: year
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
    params.require(:meter).permit(:brand, :model, :connection_type, :year_of_manufacture, features: [])
  end


end