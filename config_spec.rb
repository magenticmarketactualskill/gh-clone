require 'spec_helper'

RSpec.describe GhClone::Config do
  describe '#initialize' do
    it 'loads default configuration' do
      config = GhClone::Config.new
      expect(config.get('default_ref')).to eq('main')
      expect(config.get('format')).to eq('tar.gz')
    end
  end

  describe '#get' do
    it 'retrieves configuration values' do
      config = GhClone::Config.new
      expect(config.get('target_dir')).to eq('.')
    end
  end

  describe '#provider' do
    it 'retrieves provider configuration' do
      config = GhClone::Config.new
      gitlab = config.provider('gitlab')
      expect(gitlab).to be_a(Hash)
      expect(gitlab['base_url']).to eq('https://gitlab.com')
    end

    it 'returns nil for unknown provider' do
      config = GhClone::Config.new
      expect(config.provider('unknown')).to be_nil
    end
  end
end
