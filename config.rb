require 'yaml'
require 'fileutils'

module GhClone
  class Config
    DEFAULT_CONFIG = {
      'default_ref' => 'main',
      'target_dir' => '.',
      'format' => 'tar.gz',
      'providers' => {
        'gitlab' => {
          'base_url' => 'https://gitlab.com',
          'archive_template' => '{base_url}/{owner}/{repo}/-/archive/{ref}/{repo}-{ref}.tar.gz'
        },
        'bitbucket' => {
          'base_url' => 'https://bitbucket.org',
          'archive_template' => '{base_url}/{owner}/{repo}/get/{ref}.tar.gz'
        }
      }
    }.freeze

    attr_reader :config

    def initialize
      @config = load_config
    end

    def get(key)
      @config[key]
    end

    def provider(name)
      @config.dig('providers', name)
    end

    def self.init_config(path = '.')
      config_dir = File.join(path, '.gh-clone')
      config_file = File.join(config_dir, 'config.yml')

      if File.exist?(config_file)
        puts "Configuration file already exists at #{config_file}"
        return false
      end

      FileUtils.mkdir_p(config_dir)
      example_file = File.join(File.dirname(__FILE__), '../../.gh-clone/config.yml.example')
      
      if File.exist?(example_file)
        FileUtils.cp(example_file, config_file)
      else
        File.write(config_file, DEFAULT_CONFIG.to_yaml)
      end

      puts "Configuration file created at #{config_file}"
      true
    end

    def self.show_config
      config = new
      puts "Current Configuration:"
      puts "=" * 50
      puts config.config.to_yaml
    end

    private

    def load_config
      configs = [DEFAULT_CONFIG.dup]

      # Load global config
      global_config_path = File.expand_path('~/.gh-clone/config.yml')
      configs << YAML.load_file(global_config_path) if File.exist?(global_config_path)

      # Load local config
      local_config_path = File.join(Dir.pwd, '.gh-clone/config.yml')
      configs << YAML.load_file(local_config_path) if File.exist?(local_config_path)

      # Merge all configs (later configs override earlier ones)
      configs.reduce({}) { |merged, config| deep_merge(merged, config) }
    end

    def deep_merge(hash1, hash2)
      hash1.merge(hash2) do |key, old_val, new_val|
        if old_val.is_a?(Hash) && new_val.is_a?(Hash)
          deep_merge(old_val, new_val)
        else
          new_val
        end
      end
    end
  end
end
