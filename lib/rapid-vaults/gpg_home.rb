# serializes use of the process-global GNUPGHOME environment variable
class GpgHome
  # guards the environment variable across threads
  LOCK = Mutex.new

  # runs the block with GNUPGHOME set to the specified directory, and then restores the previous value
  def self.with(gpghome)
    # leave the environment alone when no directory was specified
    return yield if gpghome.nil?

    LOCK.synchronize do
      previous = ENV.fetch('GNUPGHOME', nil)
      ENV['GNUPGHOME'] = gpghome
      yield
    ensure
      ENV['GNUPGHOME'] = previous
    end
  end
end
