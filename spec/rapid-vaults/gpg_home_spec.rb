require_relative '../spec_helper'
require_relative '../../lib/rapid-vaults/gpg_home'

describe GpgHome do
  context '.with' do
    around do |example|
      original = ENV.fetch('GNUPGHOME', nil)
      example.run
      ENV['GNUPGHOME'] = original
    end

    it 'sets the environment variable during the block and returns the block value' do
      ENV['GNUPGHOME'] = '/original'
      expect(GpgHome.with('/other') { ENV.fetch('GNUPGHOME') }).to eq('/other')
    end
    it 'restores the previous value after the block' do
      ENV['GNUPGHOME'] = '/original'
      GpgHome.with('/other') { nil }
      expect(ENV.fetch('GNUPGHOME')).to eq('/original')
    end
    it 'unsets the environment variable after the block when it was previously unset' do
      ENV.delete('GNUPGHOME')
      GpgHome.with('/other') { nil }
      expect(ENV.key?('GNUPGHOME')).to be false
    end
    it 'restores the previous value when the block raises an error' do
      ENV['GNUPGHOME'] = '/original'
      expect { GpgHome.with('/other') { raise 'foo' } }.to raise_error('foo')
      expect(ENV.fetch('GNUPGHOME')).to eq('/original')
    end
    it 'leaves the environment variable alone when no directory is specified' do
      ENV['GNUPGHOME'] = '/original'
      expect(GpgHome.with(nil) { ENV.fetch('GNUPGHOME') }).to eq('/original')
    end
    it 'serializes concurrent blocks so that each observes its own directory' do
      observed = %w[/a /b /c /d].map do |dir|
        Thread.new { GpgHome.with(dir) { sleep(0.01); ENV.fetch('GNUPGHOME') } }
      end.map(&:value)
      expect(observed).to eq(%w[/a /b /c /d])
    end
  end
end
