require "test_helper"

class EmailVerificationTokenTest < ActiveSupport::TestCase
  test "generate creates an unverified token with a random UUID" do
    token = EmailVerificationToken.generate("someone@example.com", members(:frank).id)
    assert token.persisted?
    assert_not token.verified
    assert_equal members(:frank), token.member
    assert_match(/\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/, token.uuid)
  end

  test "requires an email and UUID" do
    token = EmailVerificationToken.new(member: members(:frank))
    assert_not token.valid?
    assert_includes token.errors[:email], "can't be blank"
    assert_includes token.errors[:uuid], "can't be blank"
  end
end
