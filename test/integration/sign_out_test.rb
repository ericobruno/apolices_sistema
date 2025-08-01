require "test_helper"

class SignOutTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "sign out route exists and responds correctly" do
    # Test that the sign out route exists
    assert_routing({ method: 'delete', path: '/users/sign_out' }, { controller: 'devise/sessions', action: 'destroy' })
    
    # Test that the route is accessible (will redirect to sign in if not authenticated)
    delete destroy_user_session_path
    assert_response :redirect
  end

  test "sign out with authenticated user" do
    # Create and sign in a user
    user = users(:test_user)
    sign_in user
    
    # Test sign out directly
    delete destroy_user_session_path
    assert_response :redirect
    
    # Follow the redirect
    follow_redirect!
    assert_response :success
    
    # Verify user is signed out by checking that we can't access protected routes
    get policies_path
    assert_response :redirect
    follow_redirect!
    assert_response :success
    # Should show login form
    assert_select "form[action*='sign_in']", true
  end
end 