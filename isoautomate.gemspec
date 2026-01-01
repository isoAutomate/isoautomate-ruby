require_relative 'lib/isoautomate/version'

Gem::Specification.new do |spec|
  spec.name          = "isoautomate"
  spec.version       = IsoAutomate::VERSION
  spec.authors       = ["isoAutomate"]
  spec.email         = ["support@isoautomate.com"]

  spec.summary       = "Ruby SDK for isoFleet Browser Orchestration."
  spec.description   = "Control remote browsers via Redis with 120+ SeleniumBase-style actions."
  spec.homepage      = "https://github.com/isoautomate/isoautomate-ruby"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{\A(?:test|spec|features)/}) }
  end
  spec.bindir        = "exe"
  spec.executables   = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Dependencies
  spec.add_dependency "redis", "~> 5.0"
  spec.add_dependency "dotenv", "~> 2.8"
end