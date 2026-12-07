require "test_helper"

# Additional validations apply when a member signs up through the public form.
class MemberSignupTest < ActiveSupport::TestCase
  setup { CurrentRequest.signup = true }

  def signup_member(**attrs)
    Member.new({
      name: "New Student",
      crsid: "ns123",
      primary_email: "ns123@cam.ac.uk",
      secondary_email: "new.student@example.com",
      institution: institutions(:trinity),
      mtype_id: 998,
      graduation_year: Date.today.year + 3
    }.merge(attrs))
  end

  test "accepts a current student with a working Cambridge address" do
    with_lookup(lookup_person(student: true)) do
      with_smtp_callout(true) do
        member = signup_member
        assert member.valid?, member.errors.full_messages.to_sentence
        assert member.ucam_mail_accepted
        assert member.ucam_lookup_record.present?
      end
    end
  end

  test "requires a secondary email" do
    with_lookup(lookup_person) do
      with_smtp_callout(true) do
        member = signup_member(secondary_email: nil)
        assert_not member.valid?
        assert_includes member.errors[:secondary_email], "can't be blank"
      end
    end
  end

  test "rejects an unknown CRSid" do
    with_lookup(nil) do
      with_smtp_callout(true) do
        member = signup_member
        assert_not member.valid?
        assert_includes member.errors[:crsid], "is not a valid CRSid"
      end
    end
  end

  test "rejects someone who is not a student" do
    with_lookup(lookup_person(student: false, staff: true)) do
      with_smtp_callout(true) do
        member = signup_member
        assert_not member.valid?
        assert_includes member.errors[:crsid], "is not a student - only students may apply for membership"
      end
    end
  end

  test "requires a CRSid for Cambridge email addresses" do
    with_smtp_callout(true) do
      member = signup_member(crsid: nil)
      assert_not member.valid?
      assert_includes member.errors[:base], "CRSid must be present for University members"
    end
  end

  test "rejects a Cambridge address the mail server does not accept" do
    with_lookup(lookup_person) do
      with_smtp_callout(false) do
        member = signup_member
        assert_not member.valid?
        assert_includes member.errors[:primary_email], "does not appear to be a valid Cambridge University email address"
      end
    end
  end

  test "rejects a Cambridge address when the mail server check fails" do
    with_lookup(lookup_person) do
      with_smtp_callout(nil) do
        member = signup_member
        assert_not member.valid?
        assert_includes member.errors[:primary_email], "could not be determined as a valid or invalid Cambridge University email address"
      end
    end
  end

  test "requires the primary email to be academic" do
    member = signup_member(crsid: nil, primary_email: "someone@gmail.com")
    assert_not member.valid?
    assert_includes member.errors[:primary_email], "does not appear to be an academic email address"
  end

  test "accepts a non-academic secondary email" do
    member = signup_member(crsid: nil, primary_email: "someone@aru.ac.uk", secondary_email: "someone@gmail.com")
    member.validate
    assert_empty member.errors[:secondary_email]
  end

  test "requires the secondary email not to be academic" do
    member = signup_member(crsid: nil, primary_email: "someone@aru.ac.uk", secondary_email: "someone@harvard.edu")
    assert_not member.valid?
    assert_includes member.errors[:secondary_email], "appears to be an academic email address"
  end
end
