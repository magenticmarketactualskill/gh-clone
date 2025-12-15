require 'open3'
require 'tmpdir'

module GhClone
  class GitHubHandler
    attr_reader :owner, :repo, :ref, :config

    def initialize(owner, repo, ref, config)
      @owner = owner
      @repo = repo
      @ref = ref
      @config = config
    end

    def clone
      check_gh_cli
      
      target_dir = File.expand_path(@config.get('target_dir'))
      archive_path = download_archive
      
      extractor = Extractor.new(archive_path, target_dir, @repo)
      final_path = extractor.extract
      
      # Clean up archive
      FileUtils.rm_f(archive_path)
      
      final_path
    end

    private

    def check_gh_cli
      stdout, stderr, status = Open3.capture3('gh', '--version')
      unless status.success?
        raise Error, "GitHub CLI (gh) is not installed. Please install it from https://cli.github.com/"
      end
    end

    def download_archive
      puts "Downloading #{@owner}/#{@repo} (ref: #{@ref}) from GitHub..."
      
      temp_dir = Dir.mktmpdir
      format = @config.get('format') == 'zip' ? 'zip' : 'tarball'
      archive_ext = format == 'zip' ? 'zip' : 'tar.gz'
      archive_path = File.join(temp_dir, "#{@repo}.#{archive_ext}")
      
      # Use gh api to download the archive
      url = "/repos/#{@owner}/#{@repo}/#{format}/#{@ref}"
      
      stdout, stderr, status = Open3.capture3('gh', 'api', url, '--paginate=false')
      
      unless status.success?
        raise Error, "Failed to download archive from GitHub: #{stderr}"
      end
      
      # Write the binary content to file
      File.binwrite(archive_path, stdout)
      
      puts "Archive downloaded to: #{archive_path}"
      archive_path
    end
  end
end
