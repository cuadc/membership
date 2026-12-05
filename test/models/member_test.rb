require "test_helper"

class MemberTest < ActiveSupport::TestCase
  def valid_member(**attrs)
    Member.new({
      name: "New Member",
      primary_email: "nm999@cam.ac.uk",
      secondary_email: "new.member@example.com",
      institution: institutions(:trinity),
      mtype: types(:ordinary),
      graduation_year: Date.today.year + 3
    }.merge(attrs))
  end

  test "fixtures are valid" do
    %i[alice bob carol dave erin frank george].each do |name|
      assert members(name).valid?, "#{name}: #{members(name).errors.full_messages.to_sentence}"
    end
  end

  test "is valid with the minimum attributes" do
    assert valid_member.valid?
  end

  test "generates a UUID on initialisation" do
    assert_match(/\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/, Member.new.uuid)
  end

  test "does not replace an existing UUID" do
    assert_equal "11111111-1111-4111-8111-111111111111", members(:alice).uuid
  end

  test "requires name, primary email and graduation year" do
    member = valid_member(name: nil, primary_email: nil, graduation_year: nil)
    assert_not member.valid?
    assert_includes member.errors[:name], "can't be blank"
    assert_includes member.errors[:primary_email], "can't be blank"
    assert_includes member.errors[:graduation_year], "can't be blank"
  end

  test "normalises crsid and email addresses to lower case" do
    member = valid_member(crsid: "NM999", primary_email: "NM999@CAM.AC.UK", secondary_email: "New.Member@Example.com")
    member.validate
    assert_equal "nm999", member.crsid
    assert_equal "nm999@cam.ac.uk", member.primary_email
    assert_equal "new.member@example.com", member.secondary_email
  end

  test "strips surrounding whitespace from attributes" do
    member = valid_member(name: "  Spacey Name  ")
    member.validate
    assert_equal "Spacey Name", member.name
  end

  test "rejects an invalid email address" do
    member = valid_member(primary_email: "not-an-email")
    assert_not member.valid?
    assert_includes member.errors[:primary_email], "is not a valid email address"
  end

  test "requires unique primary email and crsid" do
    member = valid_member(primary_email: members(:alice).primary_email, crsid: members(:alice).crsid)
    assert_not member.valid?
    assert_includes member.errors[:primary_email], "has already been taken"
    assert_includes member.errors[:crsid], "has already been taken"
  end

  test "requires the secondary email to differ from the primary email" do
    member = valid_member(secondary_email: "nm999@cam.ac.uk")
    assert_not member.valid?
    assert_includes member.errors[:secondary_email], "needs to be different"
  end

  test "rejects a primary email already used as someone's secondary email" do
    member = valid_member(primary_email: members(:alice).secondary_email)
    assert_not member.valid?
    assert_includes member.errors[:primary_email], "duplicates a preexisting secondary email"
  end

  test "rejects a secondary email already used as someone's primary email" do
    member = valid_member(secondary_email: members(:carol).primary_email)
    assert_not member.valid?
    assert_includes member.errors[:secondary_email], "duplicates a preexisting primary email"
  end

  test "secondary email is optional outside of signup" do
    assert valid_member(secondary_email: nil).valid?
  end

  test "rejects an invalid UUID" do
    member = valid_member
    member.uuid = "not-a-uuid"
    assert_not member.valid?
    assert_includes member.errors[:uuid], "is not a valid UUID"
  end

  test "scopes select members by type" do
    assert_equal [members(:alice), members(:dave), members(:george)].sort, Member.ordinary.to_a.sort
    assert_equal [members(:bob)], Member.associate.to_a
    assert_equal [members(:carol)], Member.honorary.to_a
  end

  test "graduating scope selects ordinary members graduating this year or earlier" do
    assert_equal [members(:dave)], Member.graduating.to_a
  end

  test "not_legacy_email scope excludes placeholder addresses" do
    legacy = valid_member(primary_email: "unknown-member-email-42@cuadc.org", secondary_email: nil)
    legacy.save!
    assert_not_includes Member.not_legacy_email, legacy
    assert_includes Member.not_legacy_email, members(:alice)
  end

  test "needs_linking returns members awaiting payment" do
    assert_equal [members(:erin)], Member.needs_linking.to_a
  end

  test "suspended? and banned?" do
    assert valid_member(mtype_id: 5).suspended?
    assert valid_member(mtype_id: 6).banned?
    assert_not members(:alice).suspended?
    assert_not members(:alice).banned?
  end

  test "contact_email for ordinary and honorary members is the primary email" do
    assert_equal "aa101@cam.ac.uk", members(:alice).contact_email
    assert_equal "carol@example.org", members(:carol).contact_email
  end

  test "contact_email for associate members prefers the secondary email" do
    bob = members(:bob)
    bob.secondary_email = "Bob@Example.com"
    assert_equal "bob@example.com", bob.contact_email
  end

  test "contact_email for associate members falls back to cantab for recent graduates" do
    bob = members(:bob) # CRSid cancelled in Lookup, no secondary email
    bob.graduation_year = 2019
    assert_equal "bb202@cantab.ac.uk", bob.contact_email
  end

  test "contact_email for older associate members with only a cam address is nil" do
    assert_nil members(:bob).contact_email
  end

  test "contact_email is nil for members awaiting payment or with mail disabled" do
    assert_nil members(:erin).contact_email
    alice = members(:alice)
    alice.no_mail = true
    assert_nil alice.contact_email
  end

  test "both_emails returns unique, lower-cased addresses" do
    assert_equal ["aa101@cam.ac.uk", "alice@example.com"], members(:alice).both_emails
    assert_equal ["bb202@cam.ac.uk"], members(:bob).both_emails
  end

  test "both_emails is empty when mail is disabled" do
    alice = members(:alice)
    alice.no_mail = true
    assert_empty alice.both_emails
  end

  test "Lookup-derived predicates" do
    alice = members(:alice)
    assert alice.crsid_active?
    assert alice.ucam_student?
    assert_not alice.ucam_staff?
    assert alice.ug?
    assert_not alice.pg?

    assert members(:erin).pg?

    bob = members(:bob)
    assert_not bob.crsid_active?
    assert_not bob.ucam_student?
  end

  test "Lookup-derived predicates are nil without Lookup data" do
    carol = members(:carol)
    assert_nil carol.crsid_active?
    assert_nil carol.ucam_student?
    assert_nil carol.ucam_staff?
    assert_nil carol.ug?
    assert_nil carol.pg?
  end

  test "records an audit trail when PaperTrail is enabled" do
    with_versioning do
      alice = members(:alice)
      assert_difference -> { alice.versions.count }, 1 do
        alice.update!(notes: "Paid in cash")
      end
      assert_equal [nil, "Paid in cash"], alice.versions.last.changeset["notes"]
    end
  end

  test "destroying a member destroys dependent records" do
    alice = members(:alice)
    assert_difference -> { PurchaseIngestItem.count } => -1, -> { UcamLookupRecord.count } => -1 do
      alice.destroy
    end
  end
end
