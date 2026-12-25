defmodule FeelEx.SyntaxErrorTest do
  use ExUnit.Case

  for {program, message} <- [
        {"if true", "Expected keyword then."},
        {"if true then 1", "Expected keyword else."},
        {"if true else 1 then 2", "Keyword then expected after keyword else."},
        {"for x in [1,2]", "Expected return after for"},
        {"some x in [1,2]", "Expected satisfied after some"},
        {"(1+2", "Expected ) after ("},
        {"a[1", "Expected ] after ["}
      ] do
    test "#{program} raises" do
      assert_raise ArgumentError, unquote(message), fn ->
        FeelEx.evaluate(unquote(program))
      end
    end
  end

  test "unterminated string raises" do
    assert_raise ArgumentError, ~r/Unrecognised lexeme/, fn -> FeelEx.evaluate("\"abc") end
  end
end
