require 'uri'

module GhClone
  class Detector
    GITHUB_PATTERNS = [
      %r{^https?://github\.com/([^/]+)/([^/]+?)(?:\.git)?/?$},
      %r{^git@github\.com:([^/]+)/([^/]+?)(?:\.git)?$},
      %r{^([^/]+)/([^/]+)$}  # shorthand: owner/repo
    ].freeze

    GITLAB_PATTERN = %r{^https?://gitlab\.com/([^/]+)/([^/]+?)(?:\.git)?/?$}
    BITBUCKET_PATTERN = %r{^https?://bitbucket\.org/([^/]+)/([^/]+?)(?:\.git)?/?$}

    attr_reader :url, :type, :owner, :repo, :host

    def initialize(url)
      @url = url
      detect
    end

    def github?
      @type == :github
    end

    def gitlab?
      @type == :gitlab
    end

    def bitbucket?
      @type == :bitbucket
    end

    def custom?
      @type == :custom
    end

    def repo_info
      {
        type: @type,
        owner: @owner,
        repo: @repo,
        host: @host
      }
    end

    private

    def detect
      # Check GitHub patterns
      GITHUB_PATTERNS.each do |pattern|
        if match = @url.match(pattern)
          @type = :github
          @owner = match[1]
          @repo = match[2]
          @host = 'github.com'
          return
        end
      end

      # Check GitLab
      if match = @url.match(GITLAB_PATTERN)
        @type = :gitlab
        @owner = match[1]
        @repo = match[2]
        @host = 'gitlab.com'
        return
      end

      # Check Bitbucket
      if match = @url.match(BITBUCKET_PATTERN)
        @type = :bitbucket
        @owner = match[1]
        @repo = match[2]
        @host = 'bitbucket.org'
        return
      end

      # Try to parse as generic URL
      begin
        uri = URI.parse(@url)
        if uri.host && uri.path
          path_parts = uri.path.split('/').reject(&:empty?)
          if path_parts.length >= 2
            @type = :custom
            @owner = path_parts[0]
            @repo = path_parts[1].sub(/\.git$/, '')
            @host = uri.host
            return
          end
        end
      rescue URI::InvalidURIError
        # Not a valid URI
      end

      raise Error, "Unable to parse repository URL: #{@url}"
    end
  end
end
