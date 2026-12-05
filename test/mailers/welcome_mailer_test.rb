require "test_helper"

class WelcomeMailerTest < ActionMailer::TestCase
  test "verification_email links to the verification page" do
    token = email_verification_tokens(:frank_primary)
    mail = WelcomeMailer.with(token: token).verification_email
    assert_equal ["ff505@cam.ac.uk"], mail.to
    assert_equal ["noreply@membership.cuadc.org"], mail.from
    assert_equal "CUADC Membership Email Verification", mail.subject
    assert_match "Dear Frank Fisher", mail.body.encoded
    assert_match "/verify?uuid=#{token.uuid}", mail.body.encoded
  end

  test "card_awaiting_email is sent to the member's contact address" do
    mail = WelcomeMailer.with(member: members(:alice)).card_awaiting_email
    assert_equal ["aa101@cam.ac.uk"], mail.to
    assert_equal "CUADC Membership Card", mail.subject
  end

  test "new_mem_thank_you_email is sent to the member's contact address" do
    mail = WelcomeMailer.with(member: members(:alice)).new_mem_thank_you_email
    assert_equal ["aa101@cam.ac.uk"], mail.to
    assert_equal "CUADC Membership Signup", mail.subject
  end

  test "no welcome emails are sent to members who opted out of mail" do
    alice = members(:alice)
    alice.no_mail = true
    assert_no_emails do
      WelcomeMailer.with(member: alice).card_awaiting_email.deliver_now
      WelcomeMailer.with(member: alice).new_mem_thank_you_email.deliver_now
    end
  end

  test "new_signup_notification_email notifies the committee" do
    mail = WelcomeMailer.with(member: members(:erin)).new_signup_notification_email
    assert_equal ["members@cuadc.org"], mail.to
    assert_equal ["ee404@cam.ac.uk", "erin@example.com"], mail.reply_to
    assert_equal ["chtj2@srcf.net"], mail.bcc
  end

  test "new_signup_notification_email recipient can be overridden" do
    mail = WelcomeMailer.with(member: members(:erin), to: ["a@example.com", "a@example.com"]).new_signup_notification_email
    assert_equal ["a@example.com"], mail.to
  end

  test "delivered mail is logged" do
    assert_difference -> { SentMail.count }, 1 do
      WelcomeMailer.with(member: members(:alice)).card_awaiting_email.deliver_now
    end
    sent = SentMail.last
    assert_equal "WelcomeMailer", sent.mailer_class
    assert_equal "card_awaiting_email", sent.mailer_action
    assert_match "aa101@cam.ac.uk", sent.to
  end
end
