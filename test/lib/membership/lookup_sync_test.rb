require "test_helper"

class Membership::LookupSyncTest < ActiveSupport::TestCase
  test "promotes associate members who are students again" do
    bob = members(:bob)
    with_lookup(lookup_person(student: true)) do
      capture_io { Membership::LookupSync.sync_members([bob]) }
    end
    bob.reload
    assert_equal 1, bob.mtype_id
    assert_equal Date.today.year, bob.graduation_year
    assert bob.ucam_lookup_data["student"]
  end

  test "demotes ordinary members who are no longer students" do
    alice = members(:alice)
    with_lookup(lookup_person(student: false)) do
      capture_io { Membership::LookupSync.sync_members([alice]) }
    end
    alice.reload
    assert_equal 2, alice.mtype_id
    assert_equal Date.today.year, alice.graduation_year
  end

  test "leaves members alone when Lookup has no record" do
    alice = members(:alice)
    with_lookup(nil) do
      assert_no_changes -> { alice.reload.attributes } do
        capture_io { Membership::LookupSync.sync_members([alice]) }
      end
    end
  end
end
