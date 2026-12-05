# Loaded for every spec via `--require spec_helper` in .rspec.
# Keep this file lightweight; plugin-specific setup lives in spec/helper.rb.

# Local coverage report (no external service): COVERAGE=1 bundle exec rake spec
# The HTML report is written to coverage/index.html.
if ENV["COVERAGE"]
  require "simplecov"
  SimpleCov.start do
    # SimpleCov 1.x renamed add_filter to skip; older releases (still
    # resolved on Ruby < 3.3) only have add_filter.
    respond_to?(:skip) ? skip("/spec/") : add_filter("/spec/")
    enable_coverage :branch
  end
end

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
end
