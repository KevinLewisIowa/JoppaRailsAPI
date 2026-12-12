require 'test_helper'

class HeatersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @heater = heaters(:one)
  end

  test "should get index" do
    get heaters_url, as: :json
    assert_response :success
  end

  test "should create heater" do
    assert_difference('Heater.count') do
      post heaters_url, params: { heater: { heater_status_id: @heater.heater_status_id, heater_type_id: @heater.heater_type_id, serial_number: @heater.serial_number } }, as: :json
    end

    assert_response 201
  end

  test "should create an assigned heater and interaction for a client" do
    client = clients(:one)
    HeaterType.find_or_create_by!(id: 1) do |heater_type|
      heater_type.type_description = "Fixture heater"
    end
    HeaterStatus.find_or_create_by!(id: 2) do |heater_status|
      heater_status.status_name = "Assigned"
    end

    assert_difference('Heater.count', 1) do
      assert_difference('ClientHeaterInteraction.count', 1) do
        post loan_heater_to_client_url(client_id: client.id), as: :json
      end
    end

    assert_response :created
    heater = Heater.order(:id).last
    assert_equal client.id, heater.current_client_id
    assert_equal 2, heater.heater_status_id
    interaction = ClientHeaterInteraction.find_by!(heater_id: heater.id)
    assert_equal client.id, interaction.client_id
    assert_equal 2, interaction.status_id
  end

  test "should reject an assigned heater without a client" do
    heater = Heater.new(
      heater_type_id: @heater.heater_type_id,
      heater_status_id: 2,
      serial_number: "Assigned without client"
    )

    assert_not heater.valid?
    assert_includes heater.errors[:current_client_id], "can't be blank"
  end

  test "should show heater" do
    get heater_url(@heater), as: :json
    assert_response :success
  end

  test "should update heater" do
    patch heater_url(@heater), params: { heater: { heater_status_id: @heater.heater_status_id, heater_type_id: @heater.heater_type_id, serial_number: @heater.serial_number } }, as: :json
    assert_response 200
  end

  test "should destroy heater" do
    assert_difference('Heater.count', -1) do
      delete heater_url(@heater), as: :json
    end

    assert_response 204
  end
end
