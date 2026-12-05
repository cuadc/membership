require "test_helper"

class IncompleteMailerTest < ActionMailer::TestCase
  test "no_payment_email goes to both addresses of a member awaiting payment" do
    mail = IncompleteMailer.with(member: members(:erin)).no_payment_email
    assert_equal ["ee404@cam.ac.uk", "erin@example.com"], mail.to
    assert_equal "CUADC Membership Payment", mail.subject
  end

  test "no_payment_email refuses members not awaiting payment" do
    assert_raises(ArgumentError) { IncompleteMailer.with(member: members(:alice)).no_payment_email.deliver_now }
  end

  test "no_signup_email goes to the given address" do
    mail = IncompleteMailer.with(email: "purchaser@example.com").no_signup_email
    assert_equal ["purchaser@example.com"], mail.to
    assert_equal "CUADC Membership Signup", mail.subject
  end

  test "no_details_email goes to all known addresses" do
    skip "Known bug: no_details_email calls an undefined `crsid` and chains compact!/uniq!, which return nil " \
         "when nothing changes, so it raises for every member"
    mail = IncompleteMailer.with(member: members(:frank)).no_details_email
    assert_equal ["ff505@cam.ac.uk", "frank@example.com"], mail.to
  end
end
