defmodule FeelEx.DocumentationTest do
  use ExUnit.Case
  alias FeelEx.{Functions, Value}

  doctest FeelEx.Lexer
  doctest FeelEx.Parser
  doctest FeelEx.UnaryParser
  doctest FeelEx.Expression.Evaluator

  test "string_transformation/1 returns the first matching temporal value" do
    assert Functions.string_transformation(Value.new("2024-01-01")) == Value.new(~D[2024-01-01])
    assert Functions.string_transformation(Value.new("P1D")) == Value.new(%Duration{day: 1})
    assert Functions.string_transformation(Value.new("text")) == Value.new(nil)
  end

  test "flatten/1 flattens nested lists" do
    assert Functions.flatten(Value.new([1, [2]])) == Value.new([1, 2])
  end
end
