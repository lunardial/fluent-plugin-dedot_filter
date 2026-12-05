# Changelog

All notable changes to this project are documented in this file.

## 1.0.1 - 2026-12-05

### Fixed

- `de_dot false` no longer drops every record; records now pass through
  unchanged (#6, #8).

### Changed

- `required_ruby_version` is now `>= 2.7` (#7).
- CI moved from Travis CI to GitHub Actions and runs on Ruby 2.7 and
  3.1 - 4.0 (#7).
- Gem metadata now includes `source_code_uri`, `bug_tracker_uri` and
  `rubygems_mfa_required` (#7).
- README expanded with a parameter table, examples, Docker / Helm notes and
  development instructions (#7, #8).

## 1.0.0 - 2017-12-03

### Changed

- Migrated to the Fluentd v0.14 plugin API; requires Fluentd v0.14 or later
  (#2).

## 0.2.0 - 2016-05-30

### Added

- `de_dot_nested` option to de-dot keys inside nested hashes and arrays (#1).

## 0.1.0 - 2016-03-05

- Initial release.
