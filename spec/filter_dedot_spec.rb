# -*- coding: utf-8 -*-

require 'helper'

class TestDedotFilter
  RSpec.describe Fluent::Plugin::DedotFilter do

    CONFIG = %[]

    def create_driver(conf=CONFIG)
      Fluent::Test::Driver::Filter.new(Fluent::Plugin::DedotFilter).configure(conf)
    end

    def filter_records(conf, records)
      driver = create_driver(conf)
      driver.run(default_tag: 'test') do
        records.each { |record| driver.feed(record) }
      end
      driver.filtered_records
    end

    def create_filter
      Fluent::Plugin::DedotFilter.new
    end

    before :all do
      Fluent::Test.setup
    end

    before :each do
      @text = "{'key'=>'value'}"
      @filter = create_filter
      @test_driver = create_driver
    end



    context "#filter" do

      it "de-dots keys when de_dot is true (default)" do
        records = filter_records(%[], [{"key.dot" => "value"}])
        expect(records).to eq [{"key_dot" => "value"}]
      end

      it "uses de_dot_separator" do
        records = filter_records(%[de_dot_separator -], [{"key.dot" => "value"}])
        expect(records).to eq [{"key-dot" => "value"}]
      end

      it "passes records through untouched when de_dot is false" do
        input = [{"key.dot" => "value"}, {"a.b" => {"c.d" => 1}}]
        records = filter_records(%[de_dot false], input)
        expect(records).to eq input
      end

      it "allows a separator containing '.' when de_dot is false" do
        expect { create_driver(%[de_dot false\nde_dot_separator .]) }.not_to raise_error
      end

      it "rejects a separator containing '.' when de_dot is true" do
        expect { create_driver(%[de_dot_separator .]) }.to raise_error(Fluent::ConfigError)
      end

    end

    context "#de_dot" do

      it "no error because of empty record" do
        expect(@filter.de_dot({})).to eq Hash.new
      end

      it "no error with non recursive hash" do
        @filter.de_dot_nested = false
        test_hash = {}
        test_hash["key"] = "value"
        test_hash["key.dot"] = "value.dot"
        expect_hash = {}
        expect_hash["key"] = test_hash["key"]
        expect_hash["key_dot"] = test_hash["key.dot"]
        expect(@filter.de_dot(test_hash)).to eq expect_hash
      end

      it "no error with recursive hash with de_dot_nested = false" do
        # "child_dot" => {"key"=>"value", "key.dot"=>"value.dot"}
        @filter.de_dot_nested = false
        test_child_hash = {}
        test_child_hash["key"] = "value"
        test_child_hash["key.dot"] = "value.dot"
        test_hash = {}
        test_hash["key"] = "value"
        test_hash["child.dot"] = test_child_hash
        expect_child_hash = {}
        expect_child_hash["key"] = test_child_hash["key"]
        expect_child_hash["key.dot"] = test_child_hash["key.dot"]
        expect_hash = {}
        expect_hash["key"] = "value"
        expect_hash["child_dot"] = expect_child_hash
        expect(@filter.de_dot(test_hash)).to eq expect_hash
      end

      it "no error with recursive hash with de_dot_nested = true" do
        # "child_dot" => {"key"=>"value", "key_dot"=>"value.dot"}
        @filter.de_dot_nested = true
        test_child_hash = {}
        test_child_hash["key"] = "value"
        test_child_hash["key.dot"] = "value.dot"
        test_hash = {}
        test_hash["key"] = "value"
        test_hash["child.dot"] = test_child_hash
        expect_child_hash = {}
        expect_child_hash["key"] = test_child_hash["key"]
        expect_child_hash["key_dot"] = test_child_hash["key.dot"]
        expect_hash = {}
        expect_hash["key"] = "value"
        expect_hash["child_dot"] = expect_child_hash
        expect(@filter.de_dot(test_hash)).to eq expect_hash
      end

      it "no error with recursive array with de_dot_nested = false" do
        # "child_dot" => ["test", "test.dot", {"key"=>"value", "key.dot"=>"value.dot"}]
        @filter.de_dot_nested = false
        test_child_hash = {}
        test_child_hash["key"] = "value"
        test_child_hash["key.dot"] = "value.dot"
        test_child_array = []
        test_child_array.push("test")
        test_child_array.push("test.dot")
        test_child_array.push(test_child_hash)
        test_hash = {}
        test_hash["key"] = "value"
        test_hash["child.dot"] = test_child_array
        expect_child_hash = {}
        expect_child_hash["key"] = test_child_hash["key"]
        expect_child_hash["key.dot"] = test_child_hash["key.dot"]
        expect_child_array = []
        expect_child_array.push("test")
        expect_child_array.push("test.dot")
        expect_child_array.push(expect_child_hash)
        expect_hash = {}
        expect_hash["key"] = "value"
        expect_hash["child_dot"] = expect_child_array
        expect(@filter.de_dot(test_hash)).to eq expect_hash
      end

      it "no error with recursive array with de_dot_nested = true" do
        # "child_dot" => ["test", "test.dot", {"key"=>"value", "key_dot"=>"value.dot"}]
        @filter.de_dot_nested = true
        test_child_hash = {}
        test_child_hash["key"] = "value"
        test_child_hash["key.dot"] = "value.dot"
        test_child_array = []
        test_child_array.push("test")
        test_child_array.push("test.dot")
        test_child_array.push(test_child_hash)
        test_hash = {}
        test_hash["key"] = "value"
        test_hash["child.dot"] = test_child_array
        expect_child_hash = {}
        expect_child_hash["key"] = test_child_hash["key"]
        expect_child_hash["key_dot"] = test_child_hash["key.dot"]
        expect_child_array = []
        expect_child_array.push("test")
        expect_child_array.push("test.dot")
        expect_child_array.push(expect_child_hash)
        expect_hash = {}
        expect_hash["key"] = "value"
        expect_hash["child_dot"] = expect_child_array
        expect(@filter.de_dot(test_hash)).to eq expect_hash
      end

    end

  end

end
