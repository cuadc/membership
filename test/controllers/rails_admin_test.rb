require "test_helper"

class RailsAdminTest < ActionDispatch::IntegrationTest
  test "non-sysops are redirected away" do
    sign_in_as users(:secretary)
    get rails_admin_path
    # Engine requests change the URL helpers' context, so use a literal path.
    assert_redirected_to "/"
  end

  test "sysops can use the admin dashboard and model lists" do
    sign_in_as users(:sysop)
    get rails_admin_path
    assert_response :success

    get rails_admin.index_path(model_name: "member")
    assert_response :success
    assert_match "Alice Adams", response.body
  end

  test "sysops can view member history" do
    sign_in_as users(:sysop)
    with_versioning { members(:alice).update!(notes: "History entry") }
    get rails_admin.history_show_path(model_name: "member", id: members(:alice).id)
    assert_response :success
  end
end
