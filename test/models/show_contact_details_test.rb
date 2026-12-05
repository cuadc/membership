require "test_helper"

class ShowContactDetailsTest < ActiveSupport::TestCase
  test "requires a positive integer Camdram ID and an email" do
    details = ShowContactDetails.new(camdram_id: -1)
    assert_not details.valid?
    assert_includes details.errors[:camdram_id], "must be greater than 0"
    assert_includes details.errors[:email], "can't be blank"

    assert ShowContactDetails.new(camdram_id: 42, email: "producer@example.com").valid?
  end
end
