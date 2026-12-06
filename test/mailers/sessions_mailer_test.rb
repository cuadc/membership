require "test_helper"

class SessionsMailerTest < ActionMailer::TestCase
  test "login_denied_email alerts active sysops with the login details" do
    auth = OmniAuth::AuthHash.new(provider: "ucam-raven", uid: "intruder")
    mail = SessionsMailer.with(auth_hash: auth).login_denied_email
    assert_equal [users(:sysop).email], mail.to
    assert_equal ["noreply@membership.cuadc.org"], mail.from
    assert_equal "CUADC Membership Login Attempt Denied", mail.subject
    assert_match "intruder", mail.body.encoded
  end

  test "login_denied_email is not sent when there are no active sysops" do
    users(:sysop).update!(active: false)
    assert_no_emails do
      SessionsMailer.with(auth_hash: OmniAuth::AuthHash.new(uid: "x")).login_denied_email.deliver_now
    end
  end
end
