require 'bundler/setup'
require 'gh_clone'
require 'fileutils'
require 'tmpdir'

# Set up test environment
Before do
  @test_dir = Dir.mktmpdir
  @original_dir = Dir.pwd
  Dir.chdir(@test_dir)
end

After do
  Dir.chdir(@original_dir)
  FileUtils.rm_rf(@test_dir) if @test_dir && File.exist?(@test_dir)
end
