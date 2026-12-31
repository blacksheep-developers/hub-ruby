# frozen_string_literal: true

Gem::Specification.new do |s|
  s.name = "blacksheep-hub"
  s.version = "1.2.0"
  s.summary = "The Black Sheep Hub API for Ruby"
  s.authors = ["StepStone Realty, LLC"]
  s.license = "MIT"
  s.homepage = "https://theblacksheephub.com/developers/docs"
  s.metadata = { "source_code_uri" => "https://github.com/blacksheep-developers/hub-ruby",
                 "rubygems_mfa_required" => "true" }
  s.required_ruby_version = ">= 3.1"
  s.files = Dir["lib/**/*.rb"] + %w[README.md LICENSE]
end
