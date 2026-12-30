require_relative "lib/spin_fake/version"

Gem::Specification.new do |spec|
  spec.name = "spin-fake"
  spec.version = SpinFake::VERSION
  spec.authors = ["Ruby Spins contributors"]
  spec.summary = "Deterministic synthetic test data on CRuby and Spinel"
  spec.description = "A CRuby and Spinel replacement for faker with zero runtime dependencies and compiled-in wordlists: " \
                     "seedable generators for names, emails, URLs, text, UUIDs, numbers, and dates."
  spec.license = "MIT"
  spec.homepage = "https://github.com/rubyspins/spin-fake"
  spec.metadata = {
    "changelog_uri" => "https://github.com/rubyspins/spin-fake/blob/main/CHANGELOG.md",
    "source_code_uri" => "https://github.com/rubyspins/spin-fake",
    "rubygems_mfa_required" => "true"
  }
  spec.required_ruby_version = ">= 3.4"

  # Explicit file list works before the first git commit and ships both require spellings.
  spec.files = [
    "CHANGELOG.md",
    "LICENSE",
    "README.md",
    "spin.toml",
    "spin-fake.rb",
    "spin_fake.rb",
    *Dir.glob("lib/**/*.rb", base: __dir__).sort,
    *Dir.glob("sig/**/*.rbs", base: __dir__).sort
  ].uniq
  spec.require_paths = ["lib"]
  # rbs -I sig validate checks the signatures in sig/ (bin/verify runs it).
  spec.add_development_dependency "rbs", ">= 3.4", "< 5"
end
