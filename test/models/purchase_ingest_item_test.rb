require "test_helper"

class PurchaseIngestItemTest < ActiveSupport::TestCase
  test "requires purchase details" do
    item = PurchaseIngestItem.new
    assert_not item.valid?
    %i[cid name email mtype purchased starts].each do |attr|
      assert_includes item.errors[attr], "can't be blank"
    end
  end

  test "member is optional" do
    assert purchase_ingest_items(:erin_payment).valid?
  end

  test "needs_linking returns recent unlinked purchases" do
    assert_equal [purchase_ingest_items(:erin_payment)], PurchaseIngestItem.needs_linking.to_a
  end

  test "audits updates but not creation" do
    with_versioning do
      item = PurchaseIngestItem.create!(cid: "C9", name: "X", email: "x@example.com", mtype: "Ordinary Membership",
                                        first: true, purchased: Time.current, starts: Time.current)
      assert_empty item.versions
      item.update!(member: members(:erin))
      assert_equal ["update"], item.versions.map(&:event)
    end
  end
end
