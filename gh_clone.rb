require_relative "gh_clone/version"
require_relative "gh_clone/cli"
require_relative "gh_clone/config"
require_relative "gh_clone/detector"
require_relative "gh_clone/github_handler"
require_relative "gh_clone/generic_handler"
require_relative "gh_clone/extractor"

module GhClone
  class Error < StandardError; end
end
