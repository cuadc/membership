require "test_helper"

class MiscControllerTest < ActionDispatch::IntegrationTest
  test "system info requires login" do
    get info_path
    assert_redirected_to login_path
  end

  test "system info renders for signed in users" do
    sign_in_as users(:sysop)
    get info_path
    assert_response :success
    assert_match "Member count", response.body
  end

  test "CUDAR opt-out has closed" do
    get cudar_optout_path(uuid: members(:alice).uuid)
    assert_response :success
    assert_match "you must have opted out before 7th October", response.body
  end

  test "CUDAR resignation has closed and does not delete the member" do
    assert_no_difference -> { Member.count } do
      delete cudar_resign_path(uuid: members(:alice).uuid)
    end
    assert_match "you must have opted out before 7th October", response.body
  end
end
