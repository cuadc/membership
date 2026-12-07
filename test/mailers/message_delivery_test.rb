require "test_helper"

class MessageDeliveryTest < ActionMailer::TestCase
  test "deliver_once_within skips a repeat delivery within the time range" do
    assert_emails(1) { WelcomeMailer.with(member: members(:alice)).card_awaiting_email.deliver_once_within(1.day) }
    assert_no_emails { WelcomeMailer.with(member: members(:alice)).card_awaiting_email.deliver_once_within(1.day) }
  end

  test "deliver_once_within delivers again once the time range has passed" do
    WelcomeMailer.with(member: members(:alice)).card_awaiting_email.deliver_once_within(1.day)
    travel 2.days do
      assert_emails(1) { WelcomeMailer.with(member: members(:alice)).card_awaiting_email.deliver_once_within(1.day) }
    end
  end

  test "deliver_once_within only considers the same mailer action" do
    WelcomeMailer.with(member: members(:alice)).new_mem_thank_you_email.deliver_now
    assert_emails(1) { WelcomeMailer.with(member: members(:alice)).card_awaiting_email.deliver_once_within(1.day) }
  end

  test "deliver_once_within only removes recipients who were already sent the mail" do
    SentMail.create!(mailer_class: "GraduatingMailer", mailer_action: "check_email", submitted: 1.hour.ago,
                     to: '["dd303@cam.ac.uk"]', cc: "", bcc: "")
    assert_emails(1) { GraduatingMailer.with(member: members(:dave)).check_email.deliver_once_within(1.day) }
    assert_equal ["dave@example.net"], ActionMailer::Base.deliveries.last.to
  end

  test "deliver_once_within does nothing when the mailer action sends no mail" do
    alice = members(:alice)
    alice.no_mail = true
    assert_no_emails { WelcomeMailer.with(member: alice).card_awaiting_email.deliver_once_within(1.day) }
  end
end
