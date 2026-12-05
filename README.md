# fluent-plugin-dedot_filter

[![Gem Version](https://badge.fury.io/rb/fluent-plugin-dedot_filter.svg)](https://badge.fury.io/rb/fluent-plugin-dedot_filter)
[![Test](https://github.com/lunardial/fluent-plugin-dedot_filter/actions/workflows/test.yml/badge.svg)](https://github.com/lunardial/fluent-plugin-dedot_filter/actions/workflows/test.yml)
[![downloads](https://img.shields.io/gem/dt/fluent-plugin-dedot_filter.svg)](https://rubygems.org/gems/fluent-plugin-dedot_filter)
[![MIT License](http://img.shields.io/badge/license-MIT-blue.svg?style=flat)](LICENSE)

A [Fluentd](https://www.fluentd.org/) filter plugin that replaces dots (`.`) in
record keys with another character (`_` by default).

Elasticsearch (2.x and later) and OpenSearch treat a dot in a field name as an
object path, so a key such as `kubernetes.labels.app.kubernetes.io/name` can
cause mapping conflicts or rejected documents. This filter rewrites such keys
before they reach the output plugin.

## Requirements

| fluent-plugin-dedot_filter | fluentd    | Ruby    |
|----------------------------|------------|---------|
| >= 1.0.1                   | >= v0.14.0 | >= 2.7  |
| 1.0.0                      | >= v0.14.0 | -       |
| < 1.0.0                    | v0.12.x    | -       |

The 1.x series is tested against Fluentd v1 on Ruby 2.7 and 3.1 - 4.0.

## Installation

```bash
# for fluentd v1 / fluent-package (formerly td-agent)
fluent-gem install fluent-plugin-dedot_filter

# for fluentd v0.12 / td-agent2 (legacy)
fluent-gem install fluent-plugin-dedot_filter -v "< 1.0.0"
```

Or add it to your Gemfile:

```ruby
gem "fluent-plugin-dedot_filter"
```

### Docker / Kubernetes (Helm)

Official Fluentd container images and Helm charts do not include this plugin.
If you see `Unknown filter plugin 'dedot'`, the gem is not installed in the
image. Build an image that installs it, for example:

```dockerfile
# use the Fluentd image tag you already run
FROM fluent/fluentd:v1.17-debian-1
USER root
RUN fluent-gem install fluent-plugin-dedot_filter
USER fluent
```

and point your chart at that image (or use the chart's plugin-install option,
if it has one).

## Usage

```xml
<filter kubernetes.**>
  @type             dedot
  de_dot            true
  de_dot_separator  _
  de_dot_nested     false
</filter>
```

## Parameters

| Name               | Type   | Default | Description |
|--------------------|--------|---------|-------------|
| `de_dot`           | bool   | `true`  | Enables de-dotting. When `false`, records are passed through unchanged. |
| `de_dot_separator` | string | `_`     | Replacement for each `.` in a key. Cannot be or contain `.`. |
| `de_dot_nested`    | bool   | `false` | Also rewrite keys inside nested hashes, including hashes inside (nested) arrays. |

Only keys are rewritten; values are never modified. String and Symbol keys are
de-dotted (Symbol keys stay Symbols); other keys, such as Integers, are kept as
they are.

> **Note:** versions up to 1.0.0 dropped every record when `de_dot false` was
> set ([#6](https://github.com/lunardial/fluent-plugin-dedot_filter/issues/6)).
> Upgrade if you rely on that setting.

## Example

Input record:

```json
{"app.name": "web", "kubernetes": {"labels": {"app.kubernetes.io/name": "web"}}, "msg": "a.b.c"}
```

With the default settings (`de_dot_nested false`), only top-level keys change:

```json
{"app_name": "web", "kubernetes": {"labels": {"app.kubernetes.io/name": "web"}}, "msg": "a.b.c"}
```

With `de_dot_nested true`, nested keys change as well:

```json
{"app_name": "web", "kubernetes": {"labels": {"app_kubernetes_io/name": "web"}}, "msg": "a.b.c"}
```

If two keys collide after rewriting (for example `a.b` and `a_b`), the one
that appears later in the record wins.

## Development

The easiest way to get a working environment is the included
[Dev Container](https://containers.dev/): open the repository in VS Code with
the Dev Containers extension (or in GitHub Codespaces) and choose
"Reopen in Container". Dependencies are installed automatically.

Then run:

```bash
bundle exec rake spec

# with a local coverage report (coverage/index.html)
COVERAGE=1 bundle exec rake spec
```

Without the Dev Container, any Docker host works:

```bash
docker run --rm -v "$PWD":/app -w /app ruby:3.4 \
  bash -c "bundle install && bundle exec rake spec"
```

Or, with Ruby installed locally, run `bundle install` first.

Bug reports and pull requests are welcome on
[GitHub](https://github.com/lunardial/fluent-plugin-dedot_filter).

## License

The gem is available as open source under the terms of the [MIT License](http://opensource.org/licenses/MIT).

