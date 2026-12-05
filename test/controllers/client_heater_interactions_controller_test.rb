require 'test_helper'

class ClientHeaterInteractionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @client_heater_interaction = client_heater_interactions(:one)
  end

  test "should get index" do
    get client_heater_interactions_url, as: :json
    assert_response :success
  end

  test "should create client_heater_interaction" do
    assert_difference('ClientHeaterInteraction.count') do
      post client_heater_interactions_url, params: { client_heater_interaction: { client_id: @client_heater_interaction.client_id, heater_id: @client_heater_interaction.heater_id } }, as: :json
    end

    assert_response 201
  end

  test "should show client_heater_interaction" do
    get client_heater_interaction_url(@client_heater_interaction), as: :json
    assert_response :success
  end

  test "should update client_heater_interaction" do
    patch client_heater_interaction_url(@client_heater_interaction), params: { client_heater_interaction: { client_id: @client_heater_interaction.client_id, heater_id: @client_heater_interaction.heater_id } }, as: :json
    assert_response 200
  end

  test "should destroy client_heater_interaction" do
    assert_difference('ClientHeaterInteraction.count', -1) do
      delete client_heater_interaction_url(@client_heater_interaction), as: :json
    end

    assert_response 204
  end
end
