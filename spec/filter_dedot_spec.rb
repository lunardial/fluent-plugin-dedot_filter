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
      @filter = create_filter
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

      it "uses the documented defaults" do
        filter = create_driver.instance
        # The plugin's de_dot(record) method shadows the de_dot config
        # reader, so read the configured value directly.
        expect(filter.instance_variable_get(:@de_dot)).to eq true
        expect(filter.de_dot_separator).to eq "_"
        expect(filter.de_dot_nested).to eq false
      end

      it "supports a multi-character separator" do
        records = filter_records(%[de_dot_separator __], [{"a.b.c" => 1}])
        expect(records).to eq [{"a__b__c" => 1}]
      end

      it "leaves values containing dots untouched" do
        records = filter_records(%[], [{"host.name" => "web.example.com"}])
        expect(records).to eq [{"host_name" => "web.example.com"}]
      end

      it "only rewrites top-level keys when de_dot_nested is false" do
        input = {"a.b" => {"c.d" => 1}, "e.f" => [{"g.h" => 2}]}
        records = filter_records(%[], [input])
        expect(records).to eq [{"a_b" => {"c.d" => 1}, "e_f" => [{"g.h" => 2}]}]
      end

      it "rewrites nested hash and array keys when de_dot_nested is true" do
        input = {"a.b" => {"c.d" => {"e.f" => 1}}, "g.h" => [{"i.j" => 2}, "k.l", 3]}
        records = filter_records(%[de_dot_nested true], [input])
        expect(records).to eq [{"a_b" => {"c_d" => {"e_f" => 1}}, "g_h" => [{"i_j" => 2}, "k.l", 3]}]
      end

      it "processes every record in a stream" do
        input = [{"a.b" => 1}, {"c.d" => 2}, {"no_dot" => 3}]
        records = filter_records(%[], input)
        expect(records).to eq [{"a_b" => 1}, {"c_d" => 2}, {"no_dot" => 3}]
      end

      it "does not mutate the incoming record" do
        input = {"a.b" => {"c.d" => 1}}
        filter_records(%[de_dot_nested true], [input])
        expect(input).to eq({"a.b" => {"c.d" => 1}})
      end

      it "routes records that fail to process to the error stream" do
        driver = create_driver
        allow(driver.instance).to receive(:de_dot).and_wrap_original do |original, record|
          raise "boom" if record.key?("boom")
          original.call(record)
        end
        driver.run(default_tag: 'test') do
          driver.feed({"boom" => "value"})
          driver.feed({"a.b" => "ok"})
        end
        expect(driver.filtered_records).to eq [{"a_b" => "ok"}]
        expect(driver.error_events.size).to eq 1
      end

      it "de-dots symbol keys and keeps them as symbols" do
        records = filter_records(%[], [{:"a.b" => 1, :c => 2}])
        expect(records).to eq [{:a_b => 1, :c => 2}]
      end

      it "keeps non-string keys instead of dropping the record" do
        driver = create_driver
        driver.run(default_tag: 'test') do
          driver.feed({1 => "int", nil => "nil", "a.b" => 2})
        end
        expect(driver.filtered_records).to eq [{1 => "int", nil => "nil", "a_b" => 2}]
        expect(driver.error_events).to be_empty
      end

      it "de-dots non-string keys inside nested hashes when de_dot_nested is true" do
        input = {"a.b" => {1 => "int", :"c.d" => 2}}
        records = filter_records(%[de_dot_nested true], [input])
        expect(records).to eq [{"a_b" => {1 => "int", :c_d => 2}}]
      end

      it "rewrites hashes in arrays nested in arrays when de_dot_nested is true" do
        input = {"a.b" => [[{"c.d" => 1}, ["e.f", [{"g.h" => 2}]]], {"i.j" => [[]]}]}
        records = filter_records(%[de_dot_nested true], [input])
        expect(records).to eq [{"a_b" => [[{"c_d" => 1}, ["e.f", [{"g_h" => 2}]]], {"i_j" => [[]]}]}]
      end

      it "leaves arrays nested in arrays untouched when de_dot_nested is false" do
        input = {"a.b" => [[{"c.d" => 1}]]}
        records = filter_records(%[], [input])
        expect(records).to eq [{"a_b" => [[{"c.d" => 1}]]}]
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
