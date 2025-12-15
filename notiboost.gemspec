Gem::Specification.new do |spec|
  spec.name          = "notiboost"
  spec.version       = "1.0.0"
  spec.authors       = ["NotiBoost"]
  spec.email         = ["support@notiboost.com"]

  spec.summary       = "Official Ruby SDK for NotiBoost - Notification Orchestration Platform"
  spec.description   = "Ruby client library for NotiBoost API"
  spec.homepage      = "https://github.com/notiboost/ruby-sdk"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 2.7.0"

  spec.files         = Dir["lib/**/*.rb"]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "bundler", "~> 2.0"
  spec.add_development_dependency "rake", "~> 13.0"
end

