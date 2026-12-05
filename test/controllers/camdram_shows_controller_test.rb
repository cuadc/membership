require "test_helper"

class CamdramShowsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:secretary) }

  def hamlet
    camdram_show(id: 5001, name: "Hamlet", slug: "2026-hamlet", people: [
      [101, "Alice Adams"], # ordinary member
      [102, "Bob Brown"],   # associate member
      [999, "Nora Nonmember"],
      [101, "Alice Adams"]  # appears in two roles
    ])
  end

  test "index lists upcoming society shows" do
    with_camdram_shows(hamlet) do
      get camdram_shows_path
    end
    assert_response :success
    assert_select "a", text: "Hamlet"
  end

  test "check splits participants into ordinary members and everyone else" do
    with_camdram_shows(hamlet) do
      get check_camdram_shows_path(slug: "2026-hamlet")
    end
    assert_response :success
    assert_select ".alert-success li", count: 1
    assert_select ".alert-success li a", text: "Alice Adams"
    assert_select ".alert-danger li", count: 2
    assert_select ".alert-danger li a", text: "Bob Brown"
    assert_select ".alert-danger li", text: "Nora Nonmember"
  end

  test "check requires a slug" do
    get check_camdram_shows_path(slug: "")
    assert_response :success
    assert_equal "Invalid show slug!", response.body
  end
end
