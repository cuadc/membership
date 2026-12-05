require "test_helper"

class MembersControllerTest < ActionDispatch::IntegrationTest
  def member_params(**attrs)
    {
      name: "Manual Member",
      primary_email: "manual@example.org",
      institution_id: institutions(:trinity).id,
      graduation_year: 2030,
      mtype_id: types(:honorary).id
    }.merge(attrs)
  end

  test "requires login" do
    get members_path
    assert_redirected_to login_path
  end

  test "index lists members other than pending signups" do
    sign_in_as users(:secretary)
    get members_path
    assert_response :success
    assert_select "td", text: "Alice Adams"
    assert_select "td", text: "Erin Evans", count: 0
    assert_select "td", text: "Frank Fisher", count: 0
  end

  test "list pages render" do
    sign_in_as users(:secretary)
    %w[ballot_list pending_verifications pending_signups camdram_associations_needed cards_needed].each do |page|
      get send("#{page}_members_path")
      assert_response :success, "#{page} did not render"
    end
  end

  test "show renders member details and audit history" do
    sign_in_as users(:secretary)
    with_versioning { members(:alice).update!(notes: "Committee member") }

    get member_path(members(:alice))
    assert_response :success
    assert_match "Alice Adams", response.body
    assert_match "Committee member", response.body
  end

  test "show for a missing member is not found" do
    sign_in_as users(:secretary)
    get member_path(id: 0)
    assert_response :not_found
  end

  test "edit renders" do
    sign_in_as users(:secretary)
    get edit_member_path(members(:alice))
    assert_response :success
  end

  test "update changes a member" do
    sign_in_as users(:secretary)
    patch member_path(members(:alice)), params: { member: { notes: "Updated" } }
    assert_redirected_to member_path(members(:alice))
    assert_equal "Updated", members(:alice).reload.notes
  end

  test "update re-renders the form when invalid" do
    sign_in_as users(:secretary)
    patch member_path(members(:alice)), params: { member: { primary_email: "" } }
    assert_response :success
    assert_select "form"
  end

  test "update records who made the change" do
    sign_in_as users(:secretary)
    with_versioning do
      patch member_path(members(:alice)), params: { member: { notes: "Audited" } }
    end
    assert_equal users(:secretary).id.to_s, members(:alice).versions.last.whodunnit
  end

  test "only sysops may update an inhibited member" do
    sign_in_as users(:secretary)
    assert_raises(RuntimeError) do
      patch member_path(members(:george)), params: { member: { notes: "Nope" } }
    end

    sign_in_as users(:sysop)
    patch member_path(members(:george)), params: { member: { notes: "Allowed" } }
    assert_equal "Allowed", members(:george).reload.notes
  end

  test "only sysops may create members" do
    sign_in_as users(:secretary)
    assert_raises(RuntimeError) { get new_member_path }
    assert_raises(RuntimeError) { post members_path, params: { member: member_params } }
  end

  test "sysops can create members" do
    sign_in_as users(:sysop)
    get new_member_path
    assert_response :success

    assert_difference -> { Member.count }, 1 do
      post members_path, params: { member: member_params }
    end
    assert_redirected_to member_path(Member.find_by!(primary_email: "manual@example.org"))
  end

  test "create re-renders the form when invalid" do
    sign_in_as users(:sysop)
    assert_no_difference -> { Member.count } do
      post members_path, params: { member: member_params(name: "") }
    end
    assert_response :success
  end

  test "only sysops may destroy members" do
    sign_in_as users(:secretary)
    assert_raises(RuntimeError) { delete member_path(members(:carol)) }

    sign_in_as users(:sysop)
    assert_difference -> { Member.count }, -1 do
      delete member_path(members(:carol))
    end
    assert_redirected_to members_path
  end

  test "issue_card marks the card as issued and emails the member" do
    sign_in_as users(:secretary)
    freeze_time do
      assert_emails 1 do
        post issue_card_member_path(members(:dave))
      end
      dave = members(:dave).reload
      assert_equal Date.current, dave.card_issued
      assert_not dave.needs_card
    end
    assert_redirected_to cards_needed_members_path
  end

  test "issue_card for an inhibited member is restricted to sysops" do
    sign_in_as users(:secretary)
    assert_raises(RuntimeError) { post issue_card_member_path(members(:george)) }
  end

  test "link_signups links a payment to a signup and welcomes the member" do
    sign_in_as users(:secretary)
    item = purchase_ingest_items(:erin_payment)
    purchased = item.purchased

    assert_emails 1 do
      post link_signups_members_path, params: { item: item.id, member: members(:erin).id }
    end
    assert_redirected_to pending_signups_members_path

    erin = members(:erin).reload
    assert_equal 1, erin.mtype_id
    assert erin.needs_card
    assert_equal erin, item.reload.member
    assert_equal purchased, item.purchased
  end

  test "link_signups refuses members whose CRSid is no longer a student" do
    sign_in_as users(:secretary)
    ucam_lookup_records(:erin).update!(data: lookup_person(student: false))

    assert_no_emails do
      post link_signups_members_path, params: { item: purchase_ingest_items(:erin_payment).id, member: members(:erin).id }
    end
    assert_redirected_to pending_signups_members_path
    assert_equal 999, members(:erin).reload.mtype_id
  end
end
