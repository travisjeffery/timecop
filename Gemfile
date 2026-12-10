source "https://rubygems.org"

gemspec

group :development do
  gem 'rake'
  gem 'nokogiri'
  gem 'pry'
  gem 'mocha'
  gem 'activesupport'
  gem 'tzinfo'
  gem 'i18n'
  gem 'minitest'
end

gem 'rdoc'
gem 'concurrent-ruby', '< 1.3.5' if Gem::Version.new(RUBY_VERSION) < Gem::Version.new('2.7')
gem 'psych', '< 4.0.0' if Gem::Version.new(RUBY_VERSION) < Gem::Version.new('2.6')
