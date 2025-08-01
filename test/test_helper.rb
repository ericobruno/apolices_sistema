ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"
require_relative "support/test_helpers"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
    include TestHelpers
  end
end

class ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers
  
  # Configuração específica para resolver problemas de mapeamento do Devise
  setup do
    # Garantir que o Warden esteja configurado corretamente
    Warden.test_mode!
  end
  
  teardown do
    Warden.test_reset!
  end
end

# Configuração específica para testes de controller
class ActionController::TestCase
  include Devise::Test::ControllerHelpers
  
  setup do
    Warden.test_mode!
  end
  
  teardown do
    Warden.test_reset!
  end
end
