class MetersController < ApplicationController

    def create
        meter = current_user.meters.new(meter_params)
        if meter.save
            render json: meter, status: :created
        else
            render json: { errors: meter.errors.full_messages }, status: :unprocessable_entity
        end
    end
  
end