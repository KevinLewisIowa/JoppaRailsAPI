require 'test_helper'

class AdminControllerTest < ActionDispatch::IntegrationTest
  test "route meals excludes aftercare routes" do
    regular_route = Route.create!(name: 'Regular Route', is_active: true, is_aftercare: false)
    regular_camp = LocationCamp.create!(name: 'Regular Camp', route: regular_route, is_active: true)
    Client.create!(first_name: 'Regular', last_name: 'Client', number_meals: 3, current_camp_id: regular_camp.id)

    aftercare_route = Route.create!(name: 'Tan', is_active: true, is_aftercare: true)
    aftercare_camp = LocationCamp.create!(name: 'Aftercare Camp', route: aftercare_route, is_active: true)
    Client.create!(first_name: 'Aftercare', last_name: 'Client', number_meals: 5, current_camp_id: aftercare_camp.id)

    get '/getAdminRouteNumberMeals', as: :json

    assert_response :success
    route_names = JSON.parse(response.body).map { |route| route['name'] }
    assert_includes route_names, 'Regular Route'
    assert_not_includes route_names, 'Tan'
  end
end
