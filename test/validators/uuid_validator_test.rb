require "test_helper"

class UuidValidatorTest < ActiveSupport::TestCase
  class Record
    include ActiveModel::Validations
    attr_accessor :uuid
    validates :uuid, uuid: true
  end

  def valid?(uuid)
    record = Record.new
    record.uuid = uuid
    record.valid?
  end

  test "accepts UUIDs in either case and blanks" do
    assert valid?(SecureRandom.uuid)
    assert valid?(SecureRandom.uuid.upcase)
    assert valid?(nil)
  end

  test "rejects malformed UUIDs" do
    assert_not valid?("1234")
    assert_not valid?("zzzzzzzz-zzzz-zzzz-zzzz-zzzzzzzzzzzz")
  end
end
