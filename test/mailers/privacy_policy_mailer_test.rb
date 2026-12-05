require "test_helper"

class PrivacyPolicyMailerTest < ActionMailer::TestCase
  test "policy_update_email goes to the member's contact address" do
    mail = PrivacyPolicyMailer.with(member: members(:alice)).policy_update_email
    assert_equal ["aa101@cam.ac.uk"], mail.to
    assert_equal "CUADC Privacy Policy Update", mail.subject
  end

  test "policy_update_email skips members without a usable address" do
    legacy = members(:carol)
    legacy.primary_email = "unknown-member-email-7@cuadc.org"
    assert_no_emails do
      PrivacyPolicyMailer.with(member: legacy).policy_update_email.deliver_now
      PrivacyPolicyMailer.with(member: members(:bob)).policy_update_email.deliver_now
    end
  end
end
