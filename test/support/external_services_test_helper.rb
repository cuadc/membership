# Helpers for faking the external services the app talks to (University
# Lookup, SMTP callout and Camdram) so that tests never touch the network.
module ExternalServicesTestHelper
  FakeCamdramPerson = Struct.new(:id, :name, keyword_init: true)
  FakeCamdramRole = Struct.new(:person, keyword_init: true)
  FakeCamdramShow = Struct.new(:id, :name, :slug, :roles, keyword_init: true) do
    def url_slug
      "/shows/#{slug}.json"
    end
  end
  FakeCamdramSociety = Struct.new(:shows, keyword_init: true)

  class FakeCamdramClient
    attr_reader :shows

    def initialize(shows)
      @shows = shows
    end

    def base_url
      "https://www.camdram.net"
    end

    def get_society(_id)
      FakeCamdramSociety.new(shows: shows)
    end

    def get_show(slug_or_id)
      shows.find { |show| show.slug == slug_or_id || show.id == slug_or_id } || raise("unknown show #{slug_or_id}")
    end
  end

  def camdram_show(id:, name:, slug:, people: [])
    roles = people.map { |id, name| FakeCamdramRole.new(person: FakeCamdramPerson.new(id: id, name: name)) }
    FakeCamdramShow.new(id: id, name: name, slug: slug, roles: roles)
  end

  def with_camdram_shows(*shows, &block)
    Membership::Camdram.stub(:client, FakeCamdramClient.new(shows), &block)
  end

  # A person record in the shape returned by the University Lookup relay.
  def lookup_person(student: true, staff: false, cancelled: false, groups: [])
    {
      "cancelled" => cancelled,
      "student" => student,
      "staff" => staff,
      "displayName" => "Test Person",
      "groups" => groups.map { |name| { "name" => name } },
      "attributes" => []
    }
  end

  def with_lookup(result, &block)
    Membership::Lookup.stub(:about, result, &block)
  end

  def with_smtp_callout(result, &block)
    Membership::SmtpCallout.stub(:is_accepted?, result, &block)
  end
end
