require_relative 'gpg_home'
require_relative 'output_file'

# encrypts strings using supplied encryption settings
class Encrypt
  # encrypts a string with openssl
  def self.openssl(settings)
    require 'openssl'

    # setup the encryption parameters
    cipher = OpenSSL::Cipher.new('aes-256-gcm').encrypt
    cipher.key = settings[:key]
    cipher.iv = settings[:nonce]
    cipher.auth_data = settings.key?(:pw) ? settings[:pw] : ''

    # output the encryption and associated tag
    case settings[:ui]
    when :cli
      # efficiency assignment
      encryptfile = File.join(settings[:outdir], "#{settings[:name]}encrypted.txt")
      tagfile = File.join(settings[:outdir], "#{settings[:name]}tag.txt")

      # check if already exists and no force flag
      if File.exist?(encryptfile) || File.exist?(tagfile)
        raise "#{encryptfile} or #{tagfile} already exists. Use the --force flag to overwrite existing files." unless settings[:force]
      end

      # output to file
      OutputFile.write(encryptfile, cipher.update(settings[:file]) + cipher.final, force: settings[:force])
      OutputFile.write(tagfile, cipher.auth_tag, force: settings[:force])
      puts "Your #{encryptfile} and associated #{tagfile} for this encryption have been generated."
    when :api
      # return as array
      [cipher.update(settings[:file]) + cipher.final, cipher.auth_tag]
    end
  end

  # encrypts a string with gpgme
  def self.gpgme(settings)
    require 'gpgme'

    # check if GPGHOME env was set (only output for cli so that the api does not pollute the output of the caller)
    puts "Environment variable 'GNUPGHOME' was not set. Files in #{Dir.home}/.gnupg will be used for authentication." if settings[:ui] == :cli && !ENV.fetch('GNUPGHOME', false)

    # setup the encryption parameters
    crypto = GPGME::Crypto.new(armor: true, pinentry_mode: GPGME::PINENTRY_MODE_LOOPBACK)

    # output the encryption and associated tag
    case settings[:ui]
    when :cli
      encryptfile = File.join(settings[:outdir], "#{settings[:name]}encrypted.txt")

      # check if already exists and no force flag
      if File.exist?(encryptfile)
        raise "#{encryptfile} already exists. Use the --force flag to overwrite existing files." unless settings[:force]
      end

      # output to file
      OutputFile.write(encryptfile, GpgHome.with(settings[:gpghome]) { crypto.encrypt(settings[:file], symmetric: true, password: settings[:pw]).read }, force: settings[:force])
      puts "Your #{encryptfile} for this encryption has been generated."
    when :api
      # return as string
      GpgHome.with(settings[:gpghome]) { crypto.encrypt(settings[:file], symmetric: true, password: settings[:pw]).read }
    end
  end
end
