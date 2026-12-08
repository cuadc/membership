source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.2.11"

# Active Support 7.2 passes the quirks_mode option to JSON.generate, which
# json 3 removed. Remove this pin after upgrading Rails.
gem "json", "~> 2.21"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 7.2.1"

# The original asset pipeline for Rails [https://github.com/rails/sprockets-rails]
gem "sprockets-rails"

# Use mysql as the database for Active Record
gem "mysql2", "~> 0.5"

# Use the Puma web server [https://github.com/puma/puma]
gem "puma", "~> 8.1"

# Use JavaScript with ESM import maps [https://github.com/rails/importmap-rails]
gem "importmap-rails"

# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
# gem "turbo-rails"

# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
# gem "stimulus-rails"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ mingw mswin x64_mingw jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Use Dart Sass to process CSS (needed by rails_admin's Sprockets assets)
gem "dartsass-sprockets", "~> 3.2"

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
# gem "image_processing", "~> 1.2"

# Auditing
gem "paper_trail", "~> 15.0"
gem "paper_trail-association_tracking", "~> 2.2"

# Stopping the script kiddies
gem "recaptcha", "~> 5.19"

# Static environmental configuration
gem "dotenv-rails", "~> 3.1"

# Remove whitespace from model attributes
gem "strip_attributes", "~> 1.14"

# HTTP security headers
gem "secure_headers", "~> 6.5"

# Administrator interface
gem "rails_admin", "~> 3.3"
gem "rails_admin_history_rollback", "~> 1.0"

# Static page serving
gem "high_voltage", "~> 4.0"

# Raven OmniAuth login flow
gem 'omniauth-rails_csrf_protection', '~> 1.0', '>= 1.0.1'
gem "omniauth-ucam-raven", github: "CHTJonas/omniauth-ucam-raven"

# Camdram API wrapper
gem "camdram", github: "CHTJonas/camdram-ruby", require: "camdram/client"

# Sympa mailing list API wrapper
gem 'savon', '~> 2.14'

# Date/time handling
gem "chronic", "~> 0.10.2"
gem "chronic_duration", "~> 0.10.6"
gem "datey", "~> 1.1"

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri mingw x64_mingw ]
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"

  # Add speed badges [https://github.com/MiniProfiler/rack-mini-profiler]
  # gem "rack-mini-profiler"

  # Speed up commands on slow machines / big apps [https://github.com/rails/spring]
  # gem "spring"

  # Annotate model files
  gem "annotaterb", "~> 4.26"
end

group :test do
  # Rails 7.2's test runner is incompatible with Minitest 6 (which also no
  # longer bundles Minitest::Mock). Remove this pin after upgrading Rails.
  gem "minitest", "~> 5.27"

  # Use system testing [https://guides.rubyonrails.org/testing.html#system-testing]
  gem "capybara"
  gem "selenium-webdriver", "~> 4.44"
end
