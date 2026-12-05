require "test_helper"
require "rake"

class MembershipTasksTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper
  include ActionMailer::TestCase::ClearTestDeliveries

  setup do
    Rails.application.load_tasks if Rake::Task.tasks.empty?
  end

  def run_task(name)
    capture_io { Rake::Task[name].execute }
  end

  test "process_graduates makes graduating members associates and emails them" do
    dave = members(:dave)
    out = nil
    assert_emails(1) { out, _ = run_task("membership:housekeeping:process_graduates") }
    assert_equal 2, dave.reload.mtype_id
    assert_match "dd303@cam.ac.uk", out
    assert_equal ["dave@example.net"], ActionMailer::Base.deliveries.last.to
  end

  test "new_shows lists shows without contact details" do
    shows = [camdram_show(id: 5001, name: "Hamlet", slug: "hamlet"), camdram_show(id: 5002, name: "Macbeth", slug: "macbeth")]
    out, _ = with_camdram_shows(*shows) { run_task("membership:housekeeping:new_shows") }
    assert_equal "New show IDs: [5002]\n", out
  end

  test "sync_lookup updates members with a CRSid" do
    travel_to Date.new(2026, 6, 1) do
      with_lookup(lookup_person(student: true)) { run_task("membership:housekeeping:sync_lookup") }
    end
    assert_equal 1, members(:bob).reload.mtype_id
  end

  test "sync tasks do not run over the new year" do
    travel_to Date.new(2026, 12, 31) do
      assert_no_changes -> { Member.order(:id).pluck(:mtype_id, :ucam_mail_accepted) } do
        with_lookup(->(_) { flunk "should not sync" }) { run_task("membership:housekeeping:sync_lookup") }
        with_smtp_callout(->(_) { flunk "should not sync" }) { run_task("membership:housekeeping:sync_smtp_callout") }
      end
    end
  end

  test "mail:graduands emails graduating members" do
    assert_emails(1) { run_task("membership:mail:graduands") }
    assert_equal "CUADC Membership After Graduation", ActionMailer::Base.deliveries.last.subject
  end

  test "mail:staff sends the overview report" do
    with_camdram_shows(camdram_show(id: 5001, name: "Hamlet", slug: "hamlet")) do
      assert_emails(1) { run_task("membership:mail:staff") }
    end
  end

  test "mail:shows emails each show's contacts" do
    shows = [camdram_show(id: 5001, name: "Hamlet", slug: "hamlet"), camdram_show(id: 5002, name: "Macbeth", slug: "macbeth")]
    with_camdram_shows(*shows) do
      assert_emails(1) { run_task("membership:mail:shows") }
    end
  end
end
