require 'test_helper'

class AdminsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = Admin.create!(
      email: 'regular-admin@example.com',
      password: 'Current1!Pass',
      password_confirmation: 'Current1!Pass',
      role: :admin,
      active: true
    )
    @admin_token = AdminToken.create!(
      admin: @admin,
      token: SecureRandom.hex(16),
      expires_at: 1.day.from_now
    )
  end

  test 'regular admin can change their own password' do
    patch '/admin_profile/change_password',
      params: {
        current_password: 'Current1!Pass',
        new_password: 'Updated1!Pass',
        confirm_password: 'Updated1!Pass'
      },
      headers: { 'Authorization' => "Bearer #{@admin_token.token}" },
      as: :json

    assert_response :success
    assert @admin.reload.authenticate('Updated1!Pass')
  end

  test 'regular admin cannot reset another admin password' do
    other_admin = Admin.create!(
      email: 'other-admin@example.com',
      password: 'OtherPass1!',
      password_confirmation: 'OtherPass1!',
      role: :admin,
      active: true
    )

    post "/admins/#{other_admin.id}/reset_password",
      headers: { 'Authorization' => "Bearer #{@admin_token.token}" },
      as: :json

    assert_response :unauthorized
    assert other_admin.reload.authenticate('OtherPass1!')
  end

  test 'super admin must confirm the target email before resetting a password' do
    super_admin = Admin.create!(
      email: 'super-admin@example.com',
      password: 'SuperAdmin1!Pass',
      password_confirmation: 'SuperAdmin1!Pass',
      role: :super_admin,
      active: true
    )
    super_admin_token = AdminToken.create!(
      admin: super_admin,
      token: SecureRandom.hex(16),
      expires_at: 1.day.from_now
    )
    target_admin = Admin.create!(
      email: 'target-admin@example.com',
      password: 'TargetAdmin1!Pass',
      password_confirmation: 'TargetAdmin1!Pass',
      role: :admin,
      active: true
    )
    post "/admins/#{target_admin.id}/reset_password",
      params: { confirm_email: 'someone-else@example.com' },
      headers: { 'Authorization' => "Bearer #{super_admin_token.token}" },
      as: :json

    assert_response :unprocessable_entity
    assert target_admin.reload.authenticate('TargetAdmin1!Pass')
  end

  test 'super admin can reset a password after confirming the target email' do
    super_admin = Admin.create!(
      email: 'super-admin@example.com',
      password: 'SuperAdmin1!Pass',
      password_confirmation: 'SuperAdmin1!Pass',
      role: :super_admin,
      active: true
    )
    super_admin_token = AdminToken.create!(
      admin: super_admin,
      token: SecureRandom.hex(16),
      expires_at: 1.day.from_now
    )
    target_admin = Admin.create!(
      email: 'target-admin@example.com',
      password: 'TargetAdmin1!Pass',
      password_confirmation: 'TargetAdmin1!Pass',
      role: :admin,
      active: true
    )
    target_token = AdminToken.create!(
      admin: target_admin,
      token: SecureRandom.hex(16),
      expires_at: 1.day.from_now
    )

    post "/admins/#{target_admin.id}/reset_password",
      params: { confirm_email: ' TARGET-ADMIN@example.com ' },
      headers: { 'Authorization' => "Bearer #{super_admin_token.token}" },
      as: :json

    assert_response :success
    response_body = response.parsed_body
    assert_equal 'target-admin@example.com', response_body.dig('admin', 'email')
    assert response_body['temp_password'].present?
    assert response_body.dig('admin', 'requires_password_change')
    assert_not AdminToken.exists?(id: target_token.id)
  end
end