# writes output files atomically, optionally restricting permissions for secret contents
class OutputFile
  # writes content to a path; refuses to overwrite an existing file unless forced
  def self.write(path, content, force: false, secret: false)
    # exclusive create unless overwriting is forced, which removes the race between an existence check and the write; binary mode avoids newline translation
    flags = File::WRONLY | File::CREAT | File::BINARY | (force ? File::TRUNC : File::EXCL)

    # the creation mode is subject to the umask, and is ignored for an existing file overwritten via force
    File.open(path, flags, secret ? 0o600 : 0o666) do |file|
      # restrict permissions before any contents are written, including for an existing file overwritten via force
      file.chmod(0o600) if secret
      file.write(content)
    end
  end
end
