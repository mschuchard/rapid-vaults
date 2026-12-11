require_relative 'gpg_home'
require_relative 'output_file'

# decrypts strings using supplied decryption settings
class Decrypt
  # decrypts a string with openssl
  def self.openssl(settings)
    require 'openssl'

    # setup the decryption parameters
    decipher = OpenSSL::Cipher.new('aes-256-gcm').decrypt
    decipher.key = settings[:key]
    decipher.iv = settings[:nonce]
    decipher.auth_tag = settings[:tag]
    decipher.auth_data = settings.key?(:pw) ? settings[:pw] : ''

    # output the decryption
    case settings[:ui]
    when :cli
      # efficiency assignment
      decryptfile = File.join(settings[:outdir], "#{settings[:name]}decrypted.txt")

      # check if already exists and no force flag
      if File.exist?(decryptfile)
        raise "#{decryptfile} already exists. Use the --force flag to overwrite existing files." unless settings[:force]
      end

      # output to file
      OutputFile.write(decryptfile, decipher.update(settings[:file]) + decipher.final, force: settings[:force], secret: true)
      puts "Your #{decryptfile} has been written out."
    when :api
      # output to string
      decipher.update(settings[:file]) + decipher.final
    end
  end

  # decrypts a string with gpgme
  def self.gpgme(settings)
    require 'gpgme'

    # check if GPGHOME env was set (only output for cli so that the api does not pollute the output of the caller)
    puts "Environment variable 'GNUPGHOME' was not set. Files in #{Dir.home}/.gnupg will be used for authentication." if settings[:ui] == :cli && !ENV.fetch('GNUPGHOME', false)

    # setup the decryption parameters
    encrypted = GPGME::Data.new(settings[:file])
    crypto = GPGME::Crypto.new(armor: true, pinentry_mode: GPGME::PINENTRY_MODE_LOOPBACK)

    # output the decryption
    case settings[:ui]
    when :cli
      # efficiency assignment
      decryptfile = File.join(settings[:outdir], "#{settings[:name]}decrypted.txt")

      # check if already exists and no force flag
      if File.exist?(decryptfile)
        raise "#{decryptfile} already exists. Use the --force flag to overwrite existing files." unless settings[:force]
      end

      # output to file
      OutputFile.write(decryptfile, GpgHome.with(settings[:gpghome]) { crypto.decrypt(encrypted, password: settings[:pw]).read }, force: settings[:force], secret: true)
      puts "Your #{decryptfile} has been written out."
    when :api
      # output to string
      GpgHome.with(settings[:gpghome]) { crypto.decrypt(encrypted, password: settings[:pw]).read }
    end
  end
end
