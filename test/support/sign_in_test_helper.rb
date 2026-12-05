module SignInTestHelper
  extend ActiveSupport::Concern

  included do
    teardown { OmniAuth.config.mock_auth.delete(:"ucam-raven") }
  end

  USER_AGENT = "Mozilla/5.0 (Rails integration test)"

  # Signs in through the real OmniAuth callback using OmniAuth's test mode,
  # so the session handling in SessionsController is exercised too.
  def sign_in_as(user)
    account = user.provider_accounts.first
    mock_raven_auth(account.uid)
    # Sessions record the user agent, which integration requests omit by default.
    get auth_callback_path(provider: account.provider), headers: { "User-Agent" => USER_AGENT }
    assert_redirected_to root_url
  end

  def mock_raven_auth(uid)
    OmniAuth.config.mock_auth[:"ucam-raven"] = OmniAuth::AuthHash.new(provider: "ucam-raven", uid: uid)
  end
end
