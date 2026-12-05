# fluent-plugin-dedot_filter

[![Gem Version](https://badge.fury.io/rb/fluent-plugin-dedot_filter.svg)](https://badge.fury.io/rb/fluent-plugin-dedot_filter)
[![Test](https://github.com/lunardial/fluent-plugin-dedot_filter/actions/workflows/test.yml/badge.svg)](https://github.com/lunardial/fluent-plugin-dedot_filter/actions/workflows/test.yml)
[![downloads](https://img.shields.io/gem/dt/fluent-plugin-dedot_filter.svg)](https://rubygems.org/gems/fluent-plugin-dedot_filter)
[![MIT License](http://img.shields.io/badge/license-MIT-blue.svg?style=flat)](LICENSE)

Fluentd Filter plugin to de-dot field name for elasticsearch.

## Requirements

| fluent-plugin-dedot_filter  | fluentd |
|-----------------------------|---------|
| >= 1.0.0 | >= v0.14.0 |
|  < 1.0.0 | >= v0.12.0 |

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
<filter access.apache>
  @type             dedot
  de_dot            true
  de_dot_separator  _
  de_dot_nested     false
</filter>
```

## parameters

* `de_dot` (default: true)
* `de_dot_separator` (default: '_')
* `de_dot_nested` (default: false)

`de_dot_separator` cannot be or contain '.'.
`de_dot_nested` will cause the plugin to recurse through nested structures (hashes and arrays), and remove dots in those key-names too.

## License

The gem is available as open source under the terms of the [MIT License](http://opensource.org/licenses/MIT).

