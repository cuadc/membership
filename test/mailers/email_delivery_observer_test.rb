require "test_helper"

class EmailDeliveryObserverTest < ActionMailer::TestCase
  test "logs mail built outside a mailer action instead of failing" do
    assert_difference -> { SentMail.count }, 1 do
      ApplicationMailer.new.mail(to: "someone@example.com", subject: "Ad hoc", body: "Hello").deliver
    end
    assert_equal "Unknown", SentMail.last.mailer_class
    assert_equal '["someone@example.com"]', SentMail.last.to
  end
end
