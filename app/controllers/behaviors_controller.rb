class BehaviorsController < ApplicationController
  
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

  def current_user
    Rails.logger.info "✅ Session user_id set to: #{session[:user_id]}"
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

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
    if @behavior.update(behavior_params)
      redirect_to @behavior, notice: 'Behavior was successfully updated.'
    else
      render :edit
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
end