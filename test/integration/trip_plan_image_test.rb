require "test_helper"

class TripPlanImageIntegrationTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  # 1×1ピクセルの小さなPNG画像（テスト用）
  PNG_DATA = Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==")

  setup do
    @user = create(:user)
    @plan_params = {
      title: "旅のテスト", budget: 1000, days: 1, visited_year: 2026, visited_month: 4,
      prefecture_ids: [ create(:prefecture).id ]
    }
    sign_in @user
  end

  def png_upload(name = "a.png")
    Rack::Test::UploadedFile.new(StringIO.new(PNG_DATA), "image/png", original_filename: name)
  end

  test "画像つきで投稿でき、詳細画面に画像が表示される" do
    post trip_plans_path, params: { trip_plan: @plan_params.merge(image: png_upload) }

    plan = TripPlan.last
    assert plan.image.attached?

    follow_redirect!
    assert_select "img[src*='/rails/active_storage/']"
  end

  test "画像なしでも投稿できる" do
    assert_difference "TripPlan.count", 1 do
      post trip_plans_path, params: { trip_plan: @plan_params }
    end
    assert_not TripPlan.last.image.attached?
  end

  test "画像以外のファイルは投稿できず、エラーが表示される" do
    pdf = Rack::Test::UploadedFile.new(StringIO.new("dummy"), "application/pdf", original_filename: "a.pdf")

    assert_no_difference "TripPlan.count" do
      post trip_plans_path, params: { trip_plan: @plan_params.merge(image: pdf) }
    end
    assert_response :unprocessable_content
    assert_select "li", text: /JPEG・PNG・WebPの形式にしてください/
  end

  test "一覧のカードに、画像が表示される" do
    plan = create(:trip_plan)
    plan.image.attach(io: StringIO.new(PNG_DATA), filename: "a.png", content_type: "image/png")

    get trip_plans_path

    assert_select "img[src*='/rails/active_storage/']"
  end

  test "編集で、画像を差し替えられる" do
    plan = create(:trip_plan, user: @user)
    plan.image.attach(io: StringIO.new(PNG_DATA), filename: "old.png", content_type: "image/png")

    patch trip_plan_path(plan), params: { trip_plan: { image: png_upload("new.png") } }

    assert_equal "new.png", plan.reload.image.filename.to_s
  end

  test "編集で、画像を削除できる" do
    plan = create(:trip_plan, user: @user)
    plan.image.attach(io: StringIO.new(PNG_DATA), filename: "a.png", content_type: "image/png")

    patch trip_plan_path(plan), params: { remove_image: "1", trip_plan: { title: "更新後" } }

    assert_not plan.reload.image.attached?
  end

  test "画像を削除するチェックがあっても、新しい画像を選んでいれば差し替えを優先する" do
    plan = create(:trip_plan, user: @user)
    plan.image.attach(io: StringIO.new(PNG_DATA), filename: "old.png", content_type: "image/png")

    patch trip_plan_path(plan), params: { remove_image: "1", trip_plan: { image: png_upload("new.png") } }

    assert_equal "new.png", plan.reload.image.filename.to_s
  end
end
