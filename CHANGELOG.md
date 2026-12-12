### 1.4.1 (Next)
- Fix password file setting in Puppet GPG bindings.
- Restrict permissions to owner on output files.
- Create output files exclusively unless `--force` is specified, and write them in binary mode.
- Add `gpghome` API setting for GPG encryption and decryption.
- Do not output the missing `GNUPGHOME` notice when using the API.
- Fix Puppet Strings documentation in the bindings.
- Do not package spec files in the gem.
- Bump minimum Ruby version to 3.0. This should be a minor version increment, but it is no longer possible to support Ruby < 3.0 anyway, and therefore should have no impact.

### 1.4.0
- Support specifying a custom basename for output files.
- Improve password input validation.

### 1.3.2
- Add `--force` CLI flag, and do not overwrite files by default.
- Improve output file pathing.
- Fix password file setting in Puppet bindings.
- Fix longform output directory CLI argument.

### 1.3.1
- Fix GPG keys output path message.
- Fix encrypted data validation.
- Enforce non-empty password when input.
- Validate API settings analogous to CLI.

### 1.3.0
- Bump minimum Ruby version to 2.6.
- Code optimization and validation improvements.

### 1.2.0
- Add GRPC support (alpha).
- Bump minimum Ruby version to 2.5.
- Add additional validation for key, nonce, and encrypted file contents.
- Fix erroneous argument validations for GPG when action is `generate`.

### 1.1.2
- Added checks on input files and directories.
- Fix bugs blocking bindings output.

### 1.1.1
- Added Puppet and Chef bindings.
- Add `outdir` CLI option.

### 1.1.0
- Added capability to encrypt and decrypt with GNUPG/GPG.

### 1.0.0
- Initial Release
