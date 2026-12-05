# Loaded for every spec via `--require spec_helper` in .rspec.
# Keep this file lightweight; plugin-specific setup lives in spec/helper.rb.

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
end
