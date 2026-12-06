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
    mail = IncompleteMailer.with(member: members(:frank)).no_details_email
    assert_equal ["ff505@cam.ac.uk", "frank@example.com"], mail.to
    assert_equal ["bookkeeping@membership.cuadc.org"], mail.from
    assert_equal "CUADC Membership Details", mail.subject
  end

  test "no_details_email adds alumni addresses for members with a CRSid" do
    mail = IncompleteMailer.with(member: members(:alice)).no_details_email
    assert_equal ["aa101@cam.ac.uk", "alice@example.com", "aa101@cantab.net", "aa101@cantab.ac.uk"], mail.to
  end

  test "no_details_email copes with a missing secondary email" do
    mail = IncompleteMailer.with(member: members(:bob)).no_details_email
    assert_equal ["bb202@cam.ac.uk", "bb202@cantab.net", "bb202@cantab.ac.uk"], mail.to
  end

  test "no_details_email does not duplicate existing alumni addresses" do
    alice = members(:alice)
    alice.secondary_email = "AA101@cantab.net"
    mail = IncompleteMailer.with(member: alice).no_details_email
    assert_equal ["aa101@cam.ac.uk", "aa101@cantab.net", "aa101@cantab.ac.uk"], mail.to
  end

  test "no_details_email skips placeholder addresses and members without mail" do
    carol = members(:carol)
    carol.primary_email = "unknown-member-email-7@cuadc.org"
    alice = members(:alice)
    alice.no_mail = true
    assert_no_emails do
      IncompleteMailer.with(member: carol).no_details_email.deliver_now
      IncompleteMailer.with(member: alice).no_details_email.deliver_now
    end
  end
end
