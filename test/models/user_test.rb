require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "requires a name and a valid, unique email" do
    user = User.new(name: "", email: "not-an-email")
    assert_not user.valid?
    assert_includes user.errors[:name], "can't be blank"
    assert_includes user.errors[:email], "is not a valid email address"

    duplicate = User.new(name: "Dup", email: users(:sysop).email)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email], "has already been taken"
  end

  test "from_omniauth finds the user for a known provider account" do
    auth = OmniAuth::AuthHash.new(provider: "ucam-raven", uid: "sys001")
    assert_equal users(:sysop), User.from_omniauth(auth)
  end

  test "from_omniauth returns nil for an unknown account" do
    auth = OmniAuth::AuthHash.new(provider: "ucam-raven", uid: "nobody")
    assert_nil User.from_omniauth(auth)
  end

  test "destroying a user deletes their provider accounts and sessions" do
    user = users(:secretary)
    Session.create!(user: user, login_at: Time.current, expires_at: 1.hour.from_now, ip: "127.0.0.1", user_agent: "test")
    assert_difference -> { ProviderAccount.count } => -1, -> { Session.count } => -1 do
      user.destroy
    end
  end
end
