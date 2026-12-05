require "test_helper"

class UcamLookupRecordTest < ActiveSupport::TestCase
  test "serialises data as JSON" do
    record = UcamLookupRecord.create!(member: members(:carol), data: lookup_person(student: false))
    record.reload
    assert_equal false, record.data["student"]
    assert_kind_of Hash, record.data

    raw = UcamLookupRecord.connection.select_value("SELECT data FROM ucam_lookup_records WHERE id = #{record.id}")
    assert_equal false, JSON.parse(raw)["student"]
  end

  test "requires data" do
    record = UcamLookupRecord.new(member: members(:carol), data: {})
    assert_not record.valid?
    assert_includes record.errors[:data], "can't be blank"
  end
end
