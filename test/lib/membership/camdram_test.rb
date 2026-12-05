require "test_helper"

class Membership::CamdramTest < ActiveSupport::TestCase
  test "url_for builds a Camdram web URL from an entity's API slug" do
    show = camdram_show(id: 1, name: "Hamlet", slug: "2026-hamlet")
    with_camdram_shows(show) do
      assert_equal "https://www.camdram.net/shows/2026-hamlet", Membership::Camdram.url_for(show)
    end
  end

  test "client is configured for the Camdram API" do
    assert_equal "https://www.camdram.net", Membership::Camdram.client.base_url
  end
end
