require_relative '../spec_helper'
require_relative '../../lib/rapid-vaults/generate'

describe Generate do
  context '.openssl' do
    after(:all) do
      %w[key.txt nonce.txt].each { |file| File.delete(file) }
    end

    it 'generates the key and nonce files from the cli' do
      Generate.openssl(ui: :cli, outdir: Dir.pwd, name: '')
      expect(File.file?('key.txt')).to be true
      expect(File.file?('nonce.txt')).to be true
      expect(File.read('key.txt')).to be_a(String)
      expect(File.read('nonce.txt')).to be_a(String)
    end
    it 'restricts permissions on the key file from the cli' do
      expect(File.stat('key.txt').mode & 0o777).to eq(0o600)
    end
    it 'outputs an array with the key and nonce from the api' do
      generate = Generate.openssl(ui: :api)
      expect(generate).to be_a(Array)
      expect(generate.length).to eq(2)
      expect(generate[0]).to be_a(String)
      expect(generate[1]).to be_a(String)
    end
  end

  context '.gpgme' do
    it 'raises an error for a missing GNUPGHOME variable' do
      expect { Generate.gpgme(gpgparams: File.read("#{FIXTURES_DIR}/gpgparams.txt")) }.to raise_error('Environment variable "GNUPGHOME" was not set.')
    end
    it 'generates the key files' do
      require 'fileutils'

      ENV['GNUPGHOME'] = FIXTURES_DIR

      Generate.gpgme(gpgparams: File.read("#{FIXTURES_DIR}/gpgparams.txt"), force: true)
      %w[trustdb.gpg pubring.kbx pubring.kbx~].each do |file|
        expect(File.file?("#{FIXTURES_DIR}/#{file}")).to be true
        File.delete("#{FIXTURES_DIR}/#{file}")
      end
      %w[openpgp-revocs.d private-keys-v1.d].each do |dir|
        expect(File.directory?("#{FIXTURES_DIR}/#{dir}")).to be true
        FileUtils.rm_r("#{FIXTURES_DIR}/#{dir}")
      end
      %w[S.gpg-agent random_seed].each { |file| File.delete("#{FIXTURES_DIR}/#{file}") if File.file?(file) }
    end
  end
end
