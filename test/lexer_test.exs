defmodule FeelEx.LexerTest do
  use ExUnit.Case
  import TestHelpers

  test "strings accept any character" do
    for text <- ["a_b", "_", "a#b$c%d&e'f;g^h`i|j~k", "héllo 🙂"] do
      assert_feel_result("\"" <> text <> "\"", text, :string)
    end
  end

  test "escaped quotes and backslashes" do
    assert_feel_result(~S("a\"b"), ~S(a"b), :string)
    assert_feel_result(~S("a\""), ~S(a"), :string)
    assert_feel_result(~S("a\\"), "a\\", :string)
  end

  test "comments accept any character" do
    for expression <- [
          "/* A a_b # é */ 1",
          "/* a*_ **/ 1",
          "// a:b > c+d @ é\n1",
          "1 // trailing"
        ] do
      assert_feel_result(expression, 1, :number)
    end
  end

  test "unterminated input and unknown characters raise" do
    for expression <- ["\"abc", "\"abc\\\"", "1 /* abc", "1 % 2"] do
      assert_raise ArgumentError, ~r/Unrecognised lexeme/, fn -> FeelEx.evaluate(expression) end
    end
  end
end
