require "test_helper"

class InstitutionTest < ActiveSupport::TestCase
  test "requires a name" do
    institution = Institution.new(name: " ")
    assert_not institution.valid?
    assert_includes institution.errors[:name], "can't be blank"
  end

  test "has many members" do
    assert_includes institutions(:trinity).members, members(:alice)
  end
end
