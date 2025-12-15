require 'fileutils'
require 'zip'

module GhClone
  class Extractor
    attr_reader :archive_path, :target_dir, :repo_name

    def initialize(archive_path, target_dir, repo_name)
      @archive_path = archive_path
      @target_dir = target_dir
      @repo_name = repo_name
    end

    def extract
      FileUtils.mkdir_p(@target_dir)

      if @archive_path.end_with?('.zip')
        extract_zip
      elsif @archive_path.end_with?('.tar.gz', '.tgz')
        extract_tar_gz
      else
        raise Error, "Unsupported archive format: #{@archive_path}"
      end

      final_path = File.join(@target_dir, @repo_name)
      puts "Repository extracted to: #{final_path}"
      final_path
    end

    private

    def extract_zip
      temp_dir = File.join(@target_dir, ".tmp_#{@repo_name}_#{Time.now.to_i}")
      FileUtils.mkdir_p(temp_dir)

      Zip::File.open(@archive_path) do |zip_file|
        zip_file.each do |entry|
          entry_path = File.join(temp_dir, entry.name)
          FileUtils.mkdir_p(File.dirname(entry_path))
          entry.extract(entry_path) unless File.exist?(entry_path)
        end
      end

      move_extracted_content(temp_dir)
    end

    def extract_tar_gz
      temp_dir = File.join(@target_dir, ".tmp_#{@repo_name}_#{Time.now.to_i}")
      FileUtils.mkdir_p(temp_dir)

      # Extract using system tar command
      system("tar", "-xzf", @archive_path, "-C", temp_dir) or raise Error, "Failed to extract tar.gz archive"

      move_extracted_content(temp_dir)
    end

    def move_extracted_content(temp_dir)
      # Find the top-level directory in the extracted content
      entries = Dir.entries(temp_dir).reject { |e| e == '.' || e == '..' }

      if entries.length == 1 && File.directory?(File.join(temp_dir, entries.first))
        # Single top-level directory - move its contents
        extracted_dir = File.join(temp_dir, entries.first)
      else
        # Multiple entries - use temp_dir as is
        extracted_dir = temp_dir
      end

      final_path = File.join(@target_dir, @repo_name)

      # Remove existing directory if it exists
      FileUtils.rm_rf(final_path) if File.exist?(final_path)

      # Move to final location
      FileUtils.mv(extracted_dir, final_path)

      # Clean up temp directory
      FileUtils.rm_rf(temp_dir) if File.exist?(temp_dir)
    end
  end
end
