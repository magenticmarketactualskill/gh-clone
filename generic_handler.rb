require 'net/http'
require 'uri'
require 'tmpdir'

module GhClone
  class GenericHandler
    attr_reader :owner, :repo, :ref, :host, :provider_name, :config

    def initialize(owner, repo, ref, host, provider_name, config)
      @owner = owner
      @repo = repo
      @ref = ref
      @host = host
      @provider_name = provider_name
      @config = config
    end

    def clone
      target_dir = File.expand_path(@config.get('target_dir'))
      archive_path = download_archive
      
      extractor = Extractor.new(archive_path, target_dir, @repo)
      final_path = extractor.extract
      
      # Clean up archive
      FileUtils.rm_f(archive_path)
      
      final_path
    end

    private

    def download_archive
      archive_url = build_archive_url
      puts "Downloading #{@owner}/#{@repo} (ref: #{@ref}) from #{@host}..."
      puts "URL: #{archive_url}"
      
      temp_dir = Dir.mktmpdir
      archive_ext = archive_url.end_with?('.zip') ? 'zip' : 'tar.gz'
      archive_path = File.join(temp_dir, "#{@repo}.#{archive_ext}")
      
      download_file(archive_url, archive_path)
      
      puts "Archive downloaded to: #{archive_path}"
      archive_path
    end

    def build_archive_url
      provider_config = @config.provider(@provider_name)
      
      unless provider_config
        raise Error, "Unknown provider: #{@provider_name}. Please configure it in .gh-clone/config.yml"
      end

      template = provider_config['archive_template']
      base_url = provider_config['base_url']

      # Replace placeholders in template
      url = template
        .gsub('{base_url}', base_url)
        .gsub('{owner}', @owner)
        .gsub('{repo}', @repo)
        .gsub('{ref}', @ref)

      url
    end

    def download_file(url, destination)
      uri = URI.parse(url)
      
      Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == 'https') do |http|
        request = Net::HTTP::Get.new(uri)
        
        http.request(request) do |response|
          case response
          when Net::HTTPSuccess
            File.open(destination, 'wb') do |file|
              response.read_body do |chunk|
                file.write(chunk)
              end
            end
          when Net::HTTPRedirection
            # Follow redirect
            redirect_url = response['location']
            puts "Following redirect to: #{redirect_url}"
            download_file(redirect_url, destination)
          else
            raise Error, "Failed to download archive: #{response.code} #{response.message}"
          end
        end
      end
    end
  end
end
