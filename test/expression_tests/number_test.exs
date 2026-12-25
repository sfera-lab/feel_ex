defmodule FeelEx.NumberTest do
  use ExUnit.Case
  import TestHelpers

  test "addition" do
    assert_feel_result("2+3", 5, :number)
    assert_feel_result(".5+.25", 0.75, :number)
  end

  test "subtraction with a negative result" do
    assert_feel_result("5-7", -2, :number)
  end

  test "multiplication" do
    assert_feel_result("3*4", 12, :number)
  end

  test "division" do
    assert_feel_result("10/4", 2.5, :number)
  end

  test "whole results are returned as integers" do
    assert %FeelEx.Value{value: value, type: :number} = FeelEx.evaluate("6/2")
    assert value === 3
  end

  test "exponentiation" do
    assert_feel_result("2**3", 8, :number)
  end

  test "negated operand" do
    assert_feel_result("-5+2", -3, :number)
  end

  test "subtracting a non number returns null" do
    assert_feel_result("1-\"a\"", nil, :null)
  end
end
