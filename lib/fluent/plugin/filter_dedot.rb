require 'fluent/plugin/filter'

module Fluent::Plugin
  class DedotFilter < Filter

    Fluent::Plugin.register_filter('dedot', self)

    config_param :de_dot, :bool, default: true
    config_param :de_dot_separator, :string, default: '_'
    config_param :de_dot_nested, :bool, default: false

    def initialize
      super
    end

    def configure(conf)
      super

      if @de_dot && @de_dot_separator.include?(".")
        raise Fluent::ConfigError, "Invalid de_dot_separator: cannot be or contain '.'"
      end

      if @de_dot && @de_dot_nested
        log.info "DeDot will recurse nested hashes and arrays"
      end

    end

    def filter(tag, time, record)
      # Returning nil from a filter drops the record, so pass it through
      # untouched when de-dotting is disabled.
      return record unless @de_dot

      begin
        de_dot(record)
      rescue => e
        router.emit_error_event(tag, time, record, e)
        nil
      end
    end

    def de_dot(record)
      newrecord = {}

      record.each do |key, value|
        newrecord[de_dot_key(key)] = @de_dot_nested ? de_dot_value(value) : value
      end

      newrecord
    end

    private

    # Only String and Symbol keys can contain dots; other keys (for example
    # Integer keys produced by some parsers) are kept as they are.
    def de_dot_key(key)
      case key
      when String
        key.gsub(/\./, @de_dot_separator)
      when Symbol
        key.to_s.gsub(/\./, @de_dot_separator).to_sym
      else
        key
      end
    end

    # Recurse into hashes and arrays, including arrays nested in arrays.
    def de_dot_value(value)
      case value
      when Hash
        de_dot(value)
      when Array
        value.map { |v| de_dot_value(v) }
      else
        value
      end
    end

  end
end
