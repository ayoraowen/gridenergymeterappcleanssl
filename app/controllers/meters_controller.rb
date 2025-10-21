class MetersController < ApplicationController
    
    def current_user
        Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
        @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

    def create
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

    

    def meter_params
        params.require(:meter).permit(:brand, :model, :connection_type, features: [])
    end


end