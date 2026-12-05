require "test_helper"

class Membership::LookupTest < ActiveSupport::TestCase
  test "about returns the person record without its identifier" do
    body = { result: { person: { identifier: { scheme: "crsid", value: "aa101" }, student: true } } }.to_json
    Membership::Lookup.stub(:fetch, body) do
      assert_equal({ "student" => true }, Membership::Lookup.about("aa101"))
    end
  end

  test "about returns nil for a blank CRSid without calling the API" do
    Membership::Lookup.stub(:fetch, ->(_) { flunk "should not fetch" }) do
      assert_nil Membership::Lookup.about("")
    end
  end

  test "about returns nil for unknown people and failed requests" do
    Membership::Lookup.stub(:fetch, { result: { person: nil } }.to_json) do
      assert_nil Membership::Lookup.about("zz999")
    end
    Membership::Lookup.stub(:fetch, nil) do
      assert_nil Membership::Lookup.about("zz999")
    end
  end
end
