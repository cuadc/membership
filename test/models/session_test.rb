require "test_helper"

class SessionTest < ActiveSupport::TestCase
  FakeRequest = Struct.new(:remote_ip, :user_agent)

  test "from_user_and_request creates a four hour session" do
    freeze_time do
      session = Session.from_user_and_request(users(:sysop), FakeRequest.new("192.0.2.1", "TestAgent/1.0"))
      assert session.persisted?
      assert_equal Time.current, session.login_at
      assert_equal 4.hours.from_now, session.expires_at
      assert_equal "192.0.2.1", session.ip
      assert_equal "TestAgent/1.0", session.user_agent
    end
  end

  test "expired?" do
    session = Session.from_user_and_request(users(:sysop), FakeRequest.new("192.0.2.1", "TestAgent/1.0"))
    assert_not session.expired?
    travel 4.hours do
      assert session.expired?
    end
  end

  test "requires login details" do
    session = Session.new(user: users(:sysop))
    assert_not session.valid?
    %i[login_at expires_at ip user_agent].each do |attr|
      assert_includes session.errors[attr], "can't be blank"
    end
  end
end
