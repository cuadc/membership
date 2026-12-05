require "test_helper"

class ShowsMailerTest < ActionMailer::TestCase
  def hamlet
    camdram_show(id: 5001, name: "Hamlet", slug: "2026-hamlet",
                 people: [[101, "Alice Adams"], [102, "Bob Brown"], [999, "Nora Nonmember"]])
  end

  def macbeth
    camdram_show(id: 5002, name: "Macbeth", slug: "2026-macbeth", people: [[101, "Alice Adams"]])
  end

  test "overview_email reports non-members for every show" do
    mail = with_camdram_shows(hamlet, macbeth) { ShowsMailer.overview_email.tap(&:body) }
    assert_equal ["members@cuadc.org"], mail.to
    body = mail.body.encoded
    assert_match "Hamlet:", body
    assert_match "* Bob Brown", body
    assert_match "* Nora Nonmember", body
    assert_no_match "* Alice Adams", body
    assert_match "Macbeth:", body
    assert_match "Nothing to report.", body
  end

  test "individual_email goes to the show's contacts" do
    mail = with_camdram_shows(hamlet) { ShowsMailer.with(show_id: 5001).individual_email.tap(&:body) }
    assert_equal ["producer@example.com", "director@example.com"].sort, mail.to.sort
    assert_match "membership report for Hamlet", mail.body.encoded
    assert_match "* Nora Nonmember", mail.body.encoded
  end

  test "individual_email is not sent for shows without contacts" do
    with_camdram_shows(macbeth) do
      assert_no_emails { ShowsMailer.with(show_id: 5002).individual_email.deliver_now }
    end
  end
end
