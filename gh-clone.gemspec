require_relative 'lib/gh_clone/version'

Gem::Specification.new do |spec|
  spec.name          = "gh-clone"
  spec.version       = GhClone::VERSION
  spec.authors       = ["Manus"]
  spec.email         = ["dev@manus.im"]

  spec.summary       = "Clone repositories using GitHub archives or emulated archives for other providers"
  spec.description   = "A CLI tool that clones repositories using GitHub's archive feature (via gh CLI) and emulates the same functionality for non-GitHub repositories like GitLab, Bitbucket, and custom git hosting."
  spec.homepage      = "https://github.com/manus/gh-clone"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.3.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/manus/gh-clone"
  spec.metadata["changelog_uri"] = "https://github.com/manus/gh-clone/blob/main/CHANGELOG.md"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    `git ls-files -z`.split("\x0").reject { |f| f.match(%r{\A(?:test|spec|features)/}) }
  end
  spec.bindir        = "bin"
  spec.executables   = ["gh-clone"]
  spec.require_paths = ["lib"]

  spec.add_dependency "thor", "~> 1.3"
  spec.add_dependency "rubyzip", "~> 2.3"

  spec.add_development_dependency "rspec", "~> 3.13"
  spec.add_development_dependency "cucumber", "~> 9.2"
  spec.add_development_dependency "rake", "~> 13.2"
end
