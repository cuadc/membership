require "test_helper"

class Membership::SmtpCalloutTest < ActiveSupport::TestCase
  def callout(response)
    Membership::SmtpCallout.stub(:fetch, response) do
      Membership::SmtpCallout.is_accepted?("aa101@cam.ac.uk")
    end
  end

  test "interprets the callout exit status" do
    assert_equal true, callout({ operation: "cam-smtp-callout", exitstatus: 0 }.to_json)
    assert_equal false, callout({ operation: "cam-smtp-callout", exitstatus: 1 }.to_json)
    assert_nil callout({ operation: "cam-smtp-callout", exitstatus: 2 }.to_json)
  end

  test "returns nil for unexpected or failed responses" do
    assert_nil callout({ operation: "something-else", exitstatus: 0 }.to_json)
    assert_nil callout("not json")
    assert_nil callout(nil)
  end

  test "returns nil for a blank address" do
    assert_nil Membership::SmtpCallout.is_accepted?("")
  end
end
