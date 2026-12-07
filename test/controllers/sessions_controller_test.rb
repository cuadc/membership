require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "login page is public" do
    get login_path
    assert_response :success
  end

  test "signing in with a known Raven account creates a session" do
    assert_difference -> { Session.count }, 1 do
      sign_in_as users(:secretary)
    end
    follow_redirect!
    assert_response :success
  end

  test "signing in with an unknown Raven account is denied and sysops are notified" do
    mock_raven_auth("unknown")
    assert_no_difference -> { Session.count } do
      assert_emails 1 do
        get auth_callback_path(provider: "ucam-raven"), headers: { "User-Agent" => SignInTestHelper::USER_AGENT }
      end
    end
    assert_redirected_to login_url

    mail = ActionMailer::Base.deliveries.last
    assert_equal [users(:sysop).email], mail.to
    assert_equal "CUADC Membership Login Attempt Denied", mail.subject
    assert_equal "SessionsMailer", SentMail.last.mailer_class
  end

  test "signing in with a browser records its User-Agent" do
    mock_raven_auth("sec001")
    get auth_callback_path(provider: "ucam-raven"), headers: { "User-Agent" => "TestBrowser/1.0" }
    assert_equal "TestBrowser/1.0", Session.last.user_agent
  end

  test "an inactive user cannot use the system" do
    sign_in_as users(:inactive)
    get members_path
    assert_redirected_to login_path
  end

  test "authentication failure redirects to the login page" do
    get auth_failure_path
    assert_redirected_to login_path
  end

  test "logging out ends the session" do
    sign_in_as users(:secretary)
    get logout_path
    assert_redirected_to login_path

    get members_path
    assert_redirected_to login_path
  end

  test "sessions expire after four hours" do
    sign_in_as users(:secretary)
    travel 4.hours + 1.minute do
      get members_path
      assert_redirected_to login_path
    end
  end
end
