require "test_helper"

class SignupControllerTest < ActionDispatch::IntegrationTest
  def signup_params(**attrs)
    {
      member: {
        name: "New Student",
        crsid: "ns123",
        primary_email: "ns123@cam.ac.uk",
        secondary_email: "new.student@example.com",
        institution_id: institutions(:trinity).id,
        graduation_year: Date.today.year + 3
      }.merge(attrs),
      privacy_policy: { accepted: "1" }
    }
  end

  test "signup form is public and hides restricted institutions" do
    get signup_path
    assert_response :success
    assert_select "option", text: "Trinity College"
    assert_select "option", text: "Hidden Institution", count: 0
  end

  test "a valid signup creates a member awaiting verification and emails both addresses" do
    with_lookup(lookup_person) do
      with_smtp_callout(true) do
        assert_difference -> { Member.count } => 1, -> { EmailVerificationToken.count } => 2 do
          assert_emails 2 do
            post signup_path, params: signup_params
          end
        end
      end
    end
    assert_redirected_to verify_path

    member = Member.find_by!(crsid: "ns123")
    assert_equal 998, member.mtype_id
    assert_equal ["new.student@example.com", "ns123@cam.ac.uk"],
                 ActionMailer::Base.deliveries.flat_map(&:to).sort
  end

  test "signup requires the privacy policy to be accepted" do
    params = signup_params.merge(privacy_policy: { accepted: "0" })
    assert_no_difference -> { Member.count } do
      post signup_path, params: params
    end
    assert_response :success
    assert_match "You must accept the privacy policy", response.body
  end

  test "signup rejects restricted institutions" do
    assert_no_difference -> { Member.count } do
      post signup_path, params: signup_params(institution_id: institutions(:hidden).id)
    end
    assert_response :success
    assert_match "Institution is invalid", response.body
  end

  test "signup re-renders the form when validation fails" do
    with_lookup(lookup_person(student: false)) do
      with_smtp_callout(true) do
        assert_no_difference -> { Member.count } do
          post signup_path, params: signup_params
        end
      end
    end
    assert_response :success
    assert_match "only students may apply for membership", response.body
  end

  test "verifying one of two addresses leaves the member awaiting verification" do
    get verify_path(uuid: email_verification_tokens(:frank_primary).uuid)
    assert_response :success
    assert email_verification_tokens(:frank_primary).reload.verified
    assert_equal 998, members(:frank).reload.mtype_id
  end

  test "verifying both addresses moves the member to awaiting payment" do
    email_verification_tokens(:frank_primary).update!(verified: true)

    assert_emails 1 do
      get verify_path(uuid: email_verification_tokens(:frank_secondary).uuid)
    end
    assert_redirected_to pay_path
    assert_equal 999, members(:frank).reload.mtype_id
  end

  test "an unknown verification token is not found" do
    get verify_path(uuid: "does-not-exist")
    assert_response :not_found
  end

  test "payment page is public" do
    get pay_path
    assert_response :success
  end
end
