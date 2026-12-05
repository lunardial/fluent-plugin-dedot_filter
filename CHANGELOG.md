# Changelog

All notable changes to this project are documented in this file.

## 1.1.0 - 2026-12-05

### Fixed

- Records with Symbol or Integer keys are no longer routed to the error
  stream. Symbol keys are de-dotted and stay Symbols; other non-string keys
  are kept as they are (#12).
- With `de_dot_nested true`, keys of hashes inside arrays nested in arrays are
  now rewritten (#12).

### Changed

- Gem summary and description now describe the plugin and mention
  OpenSearch (#12).
- Releases are published from GitHub Actions via RubyGems Trusted
  Publishing (#10).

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
