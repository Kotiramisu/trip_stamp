class AddTransportCostToTripPlanSpots < ActiveRecord::Migration[8.1]
  def change
    add_column :trip_plan_spots, :transport_cost, :integer
  end
end
