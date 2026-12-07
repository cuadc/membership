module ActionMailer
  class MessageDelivery < Delegator
    def deliver_once_within(timerange)
      recipients = Array(message.to).reject { |recipient| sent_to?(recipient, timerange) }
      return if recipients.empty?
      message.to = recipients
      deliver_now
    end

    private

    def sent_to?(recipient, timerange)
      pattern = "%#{SentMail.sanitize_sql_like(recipient.to_json)}%"
      SentMail.where(
        mailer_class: @mailer_class.to_s,
        mailer_action: @action.to_s,
        submitted: DateTime.now - timerange..DateTime.now)
        .where("`to` LIKE :p OR `cc` LIKE :p OR `bcc` LIKE :p", p: pattern)
        .exists?
    end
  end
end
