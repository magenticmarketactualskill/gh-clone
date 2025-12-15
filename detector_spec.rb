require 'spec_helper'

RSpec.describe GhClone::Detector do
  describe 'GitHub detection' do
    it 'detects GitHub HTTPS URLs' do
      detector = GhClone::Detector.new('https://github.com/owner/repo')
      expect(detector.github?).to be true
      expect(detector.owner).to eq('owner')
      expect(detector.repo).to eq('repo')
    end

    it 'detects GitHub shorthand' do
      detector = GhClone::Detector.new('owner/repo')
      expect(detector.github?).to be true
      expect(detector.owner).to eq('owner')
      expect(detector.repo).to eq('repo')
    end

    it 'detects GitHub SSH URLs' do
      detector = GhClone::Detector.new('git@github.com:owner/repo.git')
      expect(detector.github?).to be true
      expect(detector.owner).to eq('owner')
      expect(detector.repo).to eq('repo')
    end
  end

  describe 'GitLab detection' do
    it 'detects GitLab URLs' do
      detector = GhClone::Detector.new('https://gitlab.com/owner/repo')
      expect(detector.gitlab?).to be true
      expect(detector.owner).to eq('owner')
      expect(detector.repo).to eq('repo')
    end
  end

  describe 'Bitbucket detection' do
    it 'detects Bitbucket URLs' do
      detector = GhClone::Detector.new('https://bitbucket.org/owner/repo')
      expect(detector.bitbucket?).to be true
      expect(detector.owner).to eq('owner')
      expect(detector.repo).to eq('repo')
    end
  end

  describe 'Custom repository detection' do
    it 'detects custom git hosting URLs' do
      detector = GhClone::Detector.new('https://git.example.com/owner/repo')
      expect(detector.custom?).to be true
      expect(detector.owner).to eq('owner')
      expect(detector.repo).to eq('repo')
      expect(detector.host).to eq('git.example.com')
    end
  end

  describe 'Invalid URLs' do
    it 'raises error for invalid URLs' do
      expect {
        GhClone::Detector.new('not-a-valid-url')
      }.to raise_error(GhClone::Error)
    end
  end
end
