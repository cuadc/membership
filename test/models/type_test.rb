require "test_helper"

class TypeTest < ActiveSupport::TestCase
  test "requires a name" do
    type = Type.new(name: "  ")
    assert_not type.valid?
    assert_includes type.errors[:name], "can't be blank"
  end

  test "has many members" do
    assert_includes types(:ordinary).members, members(:alice)
  end
end
