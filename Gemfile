source 'https://rubygems.org'

gem 'bcrypt-ruby'
gem 'config'
gem 'dry-validation'
gem 'factory_bot_rails'
gem 'ffaker'
gem 'interactor', '~> 3.0'
gem 'jsonapi-serializer'
gem 'openai', '~> 0.62.0'
gem 'pg', '~> 1.1'
gem 'pry'
gem 'puma', '>= 5.0'
gem 'rails', '~> 8.0.3'
gem 'rswag'

gem 'solid_cable'
gem 'solid_cache'
gem 'solid_queue'

gem 'bootsnap', require: false
gem 'thruster', require: false

# Use Rack CORS for handling Cross-Origin Resource Sharing (CORS), making cross-origin Ajax possible
# gem "rack-cors"

group :development, :test do
  gem 'debug', platforms: %i[mri windows], require: 'debug/prelude'
  gem 'rspec-rails'
  gem 'rubocop-rails-omakase', require: false
end

group :test do
  gem 'json_matchers'
  gem 'rspec_junit_formatter'
  gem 'shoulda-matchers', '~> 5.0'
  gem 'simplecov', require: false
end

group :development do
  gem 'brakeman', require: false
  gem 'bundle-audit', require: false

  # Deploy with Capistrano
  gem 'cape'
  gem 'capistrano3-puma', github: 'seuros/capistrano-puma'
  gem 'capistrano-hook', require: false
  gem 'capistrano-rails'
  gem 'capistrano-rvm'

  gem 'fasterer', require: false
  gem 'reek', require: false
  gem 'rubocop', '~> 1.64', require: false
  gem 'rubocop-factory_bot', require: false
  gem 'rubocop-rails', '~> 2.25', require: false
  gem 'rubocop-rspec_rails', require: false

  gem 'rubocop-i18n', require: false
  gem 'rubocop-performance', require: false
  gem 'rubocop-rspec', require: false
end
