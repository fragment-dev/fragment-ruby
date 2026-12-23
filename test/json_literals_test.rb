# frozen_string_literal: true

require 'test_helper'
require 'minitest/autorun'

# An inline object is a legal literal for the JSON-shaped scalars and for nothing
# else.
class JsonLiteralsTest < Minitest::Test
  SCHEMA = GraphQL::Schema.from_definition(<<~GRAPHQL)
    scalar JSON
    scalar JSONObject
    scalar Any
    scalar SafeString
    input Entry { type: String!, parameters: JSON }
    type Query {
      json(value: JSON!): String
      jsonObject(value: JSONObject): String
      any(value: Any): String
      safeString(value: SafeString): String
      string(value: String): String
      jsonList(value: [JSON!]): String
      entry(value: Entry!): String
    }
  GRAPHQL

  {
    'json(value: {a: 1})' => true,
    'json(value: {a: $x})' => true,
    'jsonObject(value: {a: $x})' => true,
    'any(value: {a: $x})' => true,
    'jsonList(value: [{a: $x}])' => true,
    'entry(value: {type: "t", parameters: {a: $x}})' => true,
    'json(value: null)' => false,
    'string(value: {a: $x})' => false,
    'safeString(value: {a: $x})' => false,
    'entry(value: {parameters: {a: $x}})' => false,
    'entry(value: {type: {a: $x}, parameters: {a: $x}})' => false,
    'entry(value: {type: "t", unknown: {a: $x}})' => false
  }.each do |field, is_valid|
    define_method("test_#{is_valid ? 'accepts' : 'rejects'}_#{field}") do
      query = "query Q($x: String) { #{field} used: string(value: $x) }"
      errors = SCHEMA.validate(query).map(&:message)

      assert_equal is_valid, errors.empty?, errors.inspect
    end
  end
end
