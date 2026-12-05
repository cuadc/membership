require "test_helper"

class Membership::SympaSyncTest < ActiveSupport::TestCase
  test "does not contact Sympa outside production" do
    Savon.stub(:client, ->(*) { flunk "Sympa should not be contacted" }) do
      assert_nil Membership::SympaSync.sync_members([members(:alice)])
      assert_nil Membership::SympaSync.remove_member(members(:alice))
      members(:alice).update!(notes: "Triggers after_save_commit")
      members(:carol).destroy!
    end
  end
end
