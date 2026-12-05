require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "the about page is public" do
    get page_path("about")
    assert_response :success
  end

  test "the home page requires login" do
    get root_path
    assert_redirected_to login_path
  end

  test "the home page shows sysop links only to sysops" do
    sign_in_as users(:secretary)
    get root_path
    assert_response :success
    assert_select "a[href=?]", new_member_path, count: 0

    sign_in_as users(:sysop)
    get root_path
    assert_select "a[href=?]", new_member_path
  end

  test "ping is public" do
    get "/ping"
    assert_response :success
    assert_equal "pong\n", response.body
  end
end
