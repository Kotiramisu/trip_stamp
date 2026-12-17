class TripPlansController < ApplicationController
  # ログインしていない人は、ログイン画面に移動させる
  before_action :authenticate_user!, except: [ :index, :show ]

  def index
    # 投稿者もまとめて読み込み、新しい順に並べる
    @trip_plans = TripPlan.includes(:user).order(created_at: :desc).page(params[:page]).per(9)
  end

  def show
    # URLのidに対応するプランを1件取り出す
    @trip_plan = TripPlan.find(params[:id])
  end

  def new
    @trip_plan = current_user.trip_plans.build
  end

  def create
    @trip_plan = current_user.trip_plans.build(trip_plan_params)

    if @trip_plan.save
      redirect_to trip_plan_path(@trip_plan), notice: "旅プランを投稿しました"    else
      render :new, status: :unprocessable_content
    end
  end

  private

  # フォームから受け取っていい項目を限定する
  def trip_plan_params
    params.expect(trip_plan: [ :title, :budget, :days, :visited_year, :visited_month, :body ])
  end
end
