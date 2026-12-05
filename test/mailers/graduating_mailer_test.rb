require "test_helper"

class GraduatingMailerTest < ActionMailer::TestCase
  test "check_email goes to both of a graduating member's addresses" do
    mail = GraduatingMailer.with(member: members(:dave)).check_email
    assert_equal ["dd303@cam.ac.uk", "dave@example.net"], mail.to
    assert_equal ["bookkeeping@membership.cuadc.org"], mail.from
    assert_equal "CUADC Membership After Graduation", mail.subject
  end

  test "confer_email goes to an associate member's contact address" do
    bob = members(:bob)
    bob.secondary_email = "bob@example.com"
    mail = GraduatingMailer.with(member: bob).confer_email
    assert_equal ["bob@example.com"], mail.to
    assert_equal "CUADC Associate Membership", mail.subject
  end

  test "confer_email is not sent without a contact address" do
    assert_no_emails { GraduatingMailer.with(member: members(:bob)).confer_email.deliver_now }
  end

  test "confer_email refuses non-associate members" do
    assert_raises(ArgumentError) { GraduatingMailer.with(member: members(:alice)).confer_email.deliver_now }
  end
end
