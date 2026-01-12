lib = File.expand_path("../lib", __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)
require "isoautomate/version"

Gem::Specification.new do |spec|
  spec.name          = "isoautomate"
  spec.version       = Isoautomate::VERSION
  spec.authors       = ["isoAutomate Team"]
  spec.email         = ["support@isoautomate.com"]

  spec.summary       = "Official Ruby SDK for the isoAutomate Sovereign Browser Infrastructure."
  spec.description   = "Provides connectivity to the isoFleet engine via Redis for distributed browser automation."
  spec.homepage      = "https://github.com/isoautomate/isoautomate-ruby"
  spec.license       = "MIT"

  # Prevent pushing this gem to RubyGems.org by mistake - remove if you intend to publish publicly
  # spec.metadata["allowed_push_host"] = "TODO: Set to 'https://rubygems.org'"

  spec.files         = Dir.chdir(File.expand_path('..', __FILE__)) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{^(test|spec|features)/}) }
  end
  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{^exe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  spec.add_dependency "redis", ">= 4.0"
  spec.add_dependency "dotenv", ">= 2.7"
  spec.add_development_dependency "bundler", "~> 2.0"
  spec.add_development_dependency "rake", "~> 10.0"
  spec.add_development_dependency "rspec", "~> 3.0"
end