require "test_helper"

class MemberHelperTest < ActionView::TestCase
  DATA = {
    "attributes" => [
      { "scheme" => "jdCollege", "value" => "TRIN" },
      { "scheme" => "jpegPhoto", "binaryData" => "BASE64DATA" }
    ]
  }.freeze

  test "get_lookup_attribute returns the value for a scheme" do
    assert_equal "TRIN", get_lookup_attribute(DATA, "jdCollege")
    assert_nil get_lookup_attribute(DATA, "surname")
    assert_nil get_lookup_attribute({}, "jdCollege")
  end

  test "get_lookup_photo returns the photo data" do
    assert_equal "BASE64DATA", get_lookup_photo(DATA)
    assert_nil get_lookup_photo({})
  end
end
