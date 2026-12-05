ENV['RAILS_ENV'] ||= 'test'
require File.expand_path('../../config/environment', __FILE__)
require 'rails/test_help'

class ActiveSupport::TestCase
  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all

  # Add more helper methods to be used by all tests here...
end

module TestAdminAuthorization
  DEFAULT_HEADERS = { "Authorization" => "Bearer test-default-admin-token" }.freeze

  %i[get post patch put head delete].each do |method|
    define_method(method) do |path, **args|
      args[:headers] = DEFAULT_HEADERS.merge(args[:headers] || {})
      super(path, **args)
    end
  end
end

ActionDispatch::IntegrationTest.prepend(TestAdminAuthorization)
