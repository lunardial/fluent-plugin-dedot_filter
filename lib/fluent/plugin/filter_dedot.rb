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
        newkey = key.gsub(/\./, @de_dot_separator)

        # Recurse hashes and arrays:
        if @de_dot_nested
          if value.is_a? Hash
            value = de_dot value
          elsif value.is_a? Array
            value = value.map { |v| v.is_a?(Hash) ? de_dot(v) : v }
          end
        end

        newrecord[newkey] = value
      end

      newrecord
    end

  end
end
