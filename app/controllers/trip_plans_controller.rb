class TripPlansController < ApplicationController
  # ログインしていない人は、ログイン画面に移動させる
  before_action :authenticate_user!, except: [ :index, :show ]
  # 先に、自分のプランを取り出しておく
  before_action :set_my_trip_plan, only: [ :edit, :update, :destroy ]

  def index
    # 検索条件があれば絞り込み、投稿者もまとめて読み込み、新しい順に並べる
    @trip_plans = TripPlan.by_prefectures(params[:prefecture_ids])
      .by_tags(params[:tag_ids])
      .by_budget(params[:budget])
      .by_days(params[:days])
      .with_attached_image
      .includes(:user, :prefectures, :tags, trip_plan_spots: :spot)
      .order(created_at: :desc).page(params[:page]).per(9)
  end

  def show
    # URLのidに対応するプランを1件取り出す
    @trip_plan = TripPlan.with_attached_image.includes(:prefectures, :tags, trip_plan_spots: :spot).find(params[:id])
  end

  def new
    @trip_plan = current_user.trip_plans.build
  end

  def create
    @trip_plan = current_user.trip_plans.build(trip_plan_params)

    if @trip_plan.save
      redirect_to trip_plan_path(@trip_plan), notice: "旅プランを投稿しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @trip_plan.update(trip_plan_params)
      # 「削除する」にチェックがあり、新しい画像を選んでいないときだけ、画像を外す
      @trip_plan.image.purge_later if params[:remove_image] == "1" && params.dig(:trip_plan, :image).blank?
      redirect_to trip_plan_path(@trip_plan), notice: "旅プランを更新しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @trip_plan.destroy!
    redirect_to trip_plans_path, notice: "旅プランを削除しました", status: :see_other
  end

  private

  # ログイン中のユーザーが投稿したプランの中から探す
  def set_my_trip_plan
    @trip_plan = current_user.trip_plans.find(params[:id])
  end

  # フォームから受け取っていい項目を限定する
  def trip_plan_params
    params.expect(trip_plan: [
      :title, :budget, :days, :visited_year, :visited_month, :body, :image, prefecture_ids: [], tag_ids: [],
      trip_plan_spots_attributes: [ [ :id, :spot_name, :day_number, :transport, :transport_cost, :stay_duration, :cost, :_destroy ] ]
    ])
  end
end
