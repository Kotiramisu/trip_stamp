class TripPlansController < ApplicationController
  # ログインしていない人は、ログイン画面に移動させる
  before_action :authenticate_user!, except: [ :index ]

  def index
    # 投稿者もまとめて読み込み、新しい順に並べる
    @trip_plans = TripPlan.includes(:user).order(created_at: :desc).page(params[:page]).per(9)
  end

  def new
    @trip_plan = current_user.trip_plans.build
  end

  def create
    @trip_plan = current_user.trip_plans.build(trip_plan_params)

    if @trip_plan.save
      redirect_to root_path, notice: "旅プランを投稿しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  # フォームから受け取っていい項目を限定する
  def trip_plan_params
    params.expect(trip_plan: [ :title, :budget, :days, :visited_year, :visited_month, :body ])
  end
end
