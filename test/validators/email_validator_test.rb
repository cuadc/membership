require "test_helper"

class EmailValidatorTest < ActiveSupport::TestCase
  class Record
    include ActiveModel::Validations
    attr_accessor :email
    validates :email, email: true
  end

  def valid?(email)
    record = Record.new
    record.email = email
    record.valid?
  end

  test "accepts valid addresses and blanks" do
    assert valid?("someone@example.com")
    assert valid?("first.last+tag@sub.example.co.uk")
    assert valid?(nil)
    assert valid?("")
  end

  test "rejects invalid addresses" do
    assert_not valid?("someone")
    assert_not valid?("someone@localhost")
    assert_not valid?("some one@example.com")
    assert_not valid?("someone@@example.com")
  end
end
