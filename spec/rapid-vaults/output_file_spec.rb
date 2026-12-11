require_relative '../spec_helper'
require_relative '../../lib/rapid-vaults/output_file'

describe OutputFile do
  require 'tmpdir'

  context '.write' do
    around do |example|
      Dir.mktmpdir { |dir| Dir.chdir(dir) { example.run } }
    end

    it 'writes the contents to a new file' do
      OutputFile.write('out.txt', "foo\n")
      expect(File.binread('out.txt')).to eq("foo\n")
    end
    it 'restricts permissions on a new secret file' do
      OutputFile.write('out.txt', 'foo', secret: true)
      expect(File.stat('out.txt').mode & 0o777).to eq(0o600)
    end
    it 'raises an error for an existing file without force' do
      File.write('out.txt', 'original')
      expect { OutputFile.write('out.txt', 'foo') }.to raise_error(Errno::EEXIST)
      expect(File.read('out.txt')).to eq('original')
    end
    it 'overwrites an existing file with force' do
      File.write('out.txt', 'original')
      OutputFile.write('out.txt', 'foo', force: true)
      expect(File.read('out.txt')).to eq('foo')
    end
    it 'restricts permissions on an existing file overwritten with force' do
      File.write('out.txt', 'original')
      File.chmod(0o644, 'out.txt')
      OutputFile.write('out.txt', 'foo', force: true, secret: true)
      expect(File.stat('out.txt').mode & 0o777).to eq(0o600)
    end
  end
end
