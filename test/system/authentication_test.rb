require "application_system_test_case"

class AuthenticationTest < ApplicationSystemTestCase
  test "user can sign out successfully" do
    # Use the test user from fixtures
    user = users(:test_user)

    # Sign in the user
    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password123"
    click_button "Log in"

    # Verify user is signed in by checking for the user dropdown
    assert_text "Test User"
    assert_text "Admin"

    # Test sign out from sidebar
    click_button "Sair"
    
    # Verify user is signed out
    assert_text "Log in"
    assert_no_text "Test User"
  end

  test "user can sign out from dropdown menu" do
    # Use the test user from fixtures
    user = users(:test_user)

    # Sign in the user
    visit new_user_session_path
    fill_in "Email", with: user.email
    fill_in "Password", with: "password123"
    click_button "Log in"

    # Open user dropdown
    click_button "Test User"
    
    # Test sign out from dropdown
    click_button "Sair"
    
    # Verify user is signed out
    assert_text "Log in"
    assert_no_text "Test User"
  end
end 