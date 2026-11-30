# Changelog

## [1.2.0]

### Changed
- Single-file portable executable with embedded images, icon and sound.
- Resources are loaded from memory without extracting files to disk.
- Build script generates the standalone EXE and SHA256 checksum.
- The original Assets directory remains available for source builds.

## [1.1.0]

### Added
- Optional Always on top mode.
- English and Spanish interface and reminder messages.
- Compact window mode.
- Reusable build script and portable ZIP packaging.

### Fixed
- Asset paths no longer depend on the working directory.
- Improved validation of timer intervals.
- Clarified installation, timer behavior and antivirus notices in the README.

### Unchanged
- Two independent recurring timers, sound alerts and the original Easter egg.
- No input automation or game integration.
