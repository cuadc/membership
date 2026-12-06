class SessionsMailer < ApplicationMailer
  def login_denied_email
    @auth_hash = params[:auth_hash]
    recipients = User.where(sysop: true, active: true).pluck(:email)
    return if recipients.empty?
    mail(to: recipients, subject: 'CUADC Membership Login Attempt Denied')
  end
end
