ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"

# Last line of defence: the test suite empties its database, so refuse to run
# against anything that isn't clearly a test database.
test_database = ActiveRecord::Base.connection_db_config.database
unless test_database.to_s.match?(/_test(-\d+)?\z/)
  abort "Refusing to run tests against #{test_database.inspect}: the test database name must end in _test"
end

require "rails/test_help"
require "minitest/mock"

Dir[Rails.root.join("test/support/**/*.rb")].sort.each { |file| require file }

# PaperTrail is switched off by default to keep tests fast; use
# `with_versioning { ... }` in tests that care about audit history.
PaperTrail.enabled = false

# Never talk to the real Raven service from tests.
OmniAuth.config.test_mode = true

class ActiveSupport::TestCase
  include PaperTrailTestHelper
  include ExternalServicesTestHelper

  # Run tests in parallel with specified workers
  parallelize(workers: :number_of_processors)

  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all

  teardown do
    CurrentRequest.reset
    PaperTrail.request.whodunnit = nil
  end
end

class ActionDispatch::IntegrationTest
  include SignInTestHelper
end
