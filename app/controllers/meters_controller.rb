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
    def current_user
        Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
        @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
    end
  def create
    existing_meter = current_user.meters.find_by(
      brand: meter_params[:brand],
      model: meter_params[:model],
      connection_type: meter_params[:connection_type]
    )

    if existing_meter
      render json: { error: "Meter with the same brand, model, and connection type already exists." }, status: :unprocessable_entity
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
        meters = Meter.all
        render json: meters, status: :ok
    end
  private

  def meter_params
    params.require(:meter).permit(:brand, :model, :connection_type, features: [])
  end


end