require 'thor'

module GhClone
  class CLI < Thor
    class_option :verbose, type: :boolean, aliases: '-v', desc: 'Enable verbose output'

    desc "clone REPOSITORY", "Clone a repository using archive download"
    method_option :ref, type: :string, aliases: '-r', desc: 'Branch, tag, or commit to clone'
    method_option :target_dir, type: :string, aliases: '-t', desc: 'Target directory for cloning'
    method_option :provider, type: :string, aliases: '-p', desc: 'Provider name for custom git hosting'
    def clone(repository)
      config = Config.new
      
      # Override config with command-line options
      ref = options[:ref] || config.get('default_ref')
      target_dir = options[:target_dir] || config.get('target_dir')
      
      # Update config with overrides
      config.config['target_dir'] = target_dir if options[:target_dir]
      
      # Detect repository type
      detector = Detector.new(repository)
      info = detector.repo_info
      
      puts "Detected repository: #{info[:type]} - #{info[:owner]}/#{info[:repo]}"
      
      # Choose appropriate handler
      handler = case info[:type]
      when :github
        GitHubHandler.new(info[:owner], info[:repo], ref, config)
      when :gitlab
        GenericHandler.new(info[:owner], info[:repo], ref, info[:host], 'gitlab', config)
      when :bitbucket
        GenericHandler.new(info[:owner], info[:repo], ref, info[:host], 'bitbucket', config)
      when :custom
        provider_name = options[:provider]
        unless provider_name
          raise Error, "Custom repository detected. Please specify --provider option."
        end
        GenericHandler.new(info[:owner], info[:repo], ref, info[:host], provider_name, config)
      else
        raise Error, "Unsupported repository type: #{info[:type]}"
      end
      
      # Clone the repository
      final_path = handler.clone
      puts "\n✓ Successfully cloned to: #{final_path}"
      
    rescue Error => e
      puts "Error: #{e.message}"
      exit 1
    rescue StandardError => e
      puts "Unexpected error: #{e.message}"
      puts e.backtrace if options[:verbose]
      exit 1
    end

    desc "init", "Initialize configuration file"
    method_option :global, type: :boolean, aliases: '-g', desc: 'Create global configuration'
    def init
      path = options[:global] ? File.expand_path('~') : Dir.pwd
      Config.init_config(path)
    rescue StandardError => e
      puts "Error: #{e.message}"
      exit 1
    end

    desc "config", "Show current configuration"
    def config
      Config.show_config
    rescue StandardError => e
      puts "Error: #{e.message}"
      exit 1
    end

    desc "version", "Show version"
    def version
      puts "gh-clone version #{VERSION}"
    end

    # Make clone the default command
    default_task :clone

    def self.exit_on_failure?
      true
    end
  end
end
