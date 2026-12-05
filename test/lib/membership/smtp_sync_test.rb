require "test_helper"

class Membership::SmtpSyncTest < ActiveSupport::TestCase
  test "records whether each member's address is accepted" do
    alice = members(:alice)
    with_smtp_callout(false) do
      Membership::SmtpSync.sync_members([alice])
    end
    assert_equal false, alice.reload.ucam_mail_accepted
  end

  test "leaves the flag alone when the callout fails" do
    alice = members(:alice)
    with_smtp_callout(nil) do
      capture_io { Membership::SmtpSync.sync_members([alice]) }
    end
    assert_nil alice.reload.ucam_mail_accepted
  end
end
