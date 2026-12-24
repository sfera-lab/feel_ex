defmodule FeelEx.UnaryParser do
  @moduledoc """
  Used to get an abstract syntax tree of a unary test given a sequence of tokens.

  A unary test is rewritten as an ordinary expression on the input value, which is
  available under the name `?`:

  - `< 5` becomes `? < 5`.
  - `[2..5)` becomes `? >= 2 and ? < 5`.
  - `5` becomes `? = 5`.
  - `not(5)` becomes `not(? = 5)`.
  - A test which already contains `?` is parsed as it is.

  Tests separated by commas are joined with `or`.
  """
  require Logger
  alias FeelEx.{Token, Parser, Helper, Expression}

  @doc """
  Builds the syntax tree of a unary test from its tokens.

  Comment tokens must be removed beforehand.

  ## Examples

      iex> expression = FeelEx.UnaryParser.parse_unary_expression(FeelEx.Lexer.tokens("< 5"))
      iex> expression.child.type
      :lt
  """
  @spec parse_unary_expression([Token.t()]) :: Expression.t()
  def parse_unary_expression(tokens) do
    tokens =
      if List.last(tokens).type == :eof do
        List.delete_at(tokens, -1)
      else
        tokens
      end

    cond do
      hd(tokens).type == :left_square_bracket or hd(tokens).type == :left_parenthesis ->
        [tokens]

      true ->
        Helper.get_list_values(tokens)
    end
    |> build_unary_expression_tree()
  end

  defp build_unary_expression_tree([l, [%FeelEx.Token{type: :and} | rem]])
       when is_list(l) do
    Expression.BinaryOp.new(
      :and,
      Helper.filter_expression(do_parse_unary_expression(l)),
      Helper.filter_expression(do_parse_unary_expression(rem))
    )
  end

  defp build_unary_expression_tree([l, [%FeelEx.Token{type: :and} | rem] | rest])
       when is_list(l) do
    and_tree =
      Expression.BinaryOp.new(
        :and,
        Helper.filter_expression(do_parse_unary_expression(l)),
        Helper.filter_expression(do_parse_unary_expression(rem))
      )

    Expression.BinaryOp.new(
      :or,
      and_tree,
      build_unary_expression_tree(rest)
    )
  end

  defp build_unary_expression_tree([l1, l2]) when is_list(l1) and is_list(l2) do
    Expression.BinaryOp.new(
      :or,
      Helper.filter_expression(do_parse_unary_expression(l1)),
      Helper.filter_expression(do_parse_unary_expression(l2))
    )
  end

  defp build_unary_expression_tree([l]) when is_list(l) do
    do_parse_unary_expression(l)
  end

  defp build_unary_expression_tree([l1 | rest]) when is_list(l1) do
    Expression.BinaryOp.new(
      :or,
      Helper.filter_expression(do_parse_unary_expression(l1)),
      Helper.filter_expression(build_unary_expression_tree(rest))
    )
  end

  @doc false
  def do_parse_unary_expression([%Token{type: type} | _] = tokens)
      when type in [
             :geq,
             :leq,
             :gt,
             :lt
           ] do
    Parser.parse_expression([%Token{type: :name, value: "?"} | tokens])
  end

  def do_parse_unary_expression([%Token{type: type} | _] = tokens)
      when type in [
             :left_square_bracket,
             :left_parenthesis
           ] do
    last_item =
      List.last(tokens)

    compare_token =
      cond do
        type == :left_square_bracket -> %Token{value: ">=", type: :geq}
        type == :left_parenthesis -> %Token{value: ">", type: :gt}
      end

    tokens =
      tokens
      |> tl()
      |> List.delete_at(-1)

    dd_index =
      Enum.find_index(tokens, fn value -> value.type == :double_dot end)

    cond do
      last_item.type == :right_parenthesis and not is_nil(dd_index) ->
        left_tokens =
          [%Token{type: :name, value: "?"}, compare_token] ++
            Enum.slice(tokens, 0..(dd_index - 1))

        right_tokens =
          [%Token{type: :name, value: "?"}, %Token{value: "<", type: :lt}] ++
            Enum.slice(tokens, (dd_index + 1)..-1//1)

        Parser.parse_expression(left_tokens ++ [%Token{type: :and, value: "and"}] ++ right_tokens)

      last_item.type == :right_square_bracket and not is_nil(dd_index) ->
        left_tokens =
          [%Token{type: :name, value: "?"}, compare_token] ++
            Enum.slice(tokens, 0..(dd_index - 1))

        right_tokens =
          [%Token{type: :name, value: "?"}, %Token{value: "<=", type: :leq}] ++
            Enum.slice(tokens, (dd_index + 1)..-1//1)

        Parser.parse_expression(left_tokens ++ [%Token{type: :and, value: "and"}] ++ right_tokens)

      true ->
        raise ArgumentError, message: "Expected ],) to close interval, or .. to seperate interval"
    end
  end

  def do_parse_unary_expression([
        %Token{type: :name, value: "not"} | [%Token{type: :left_parenthesis} | tokens]
      ]) do
    tokens =
      if List.last(tokens).type == :right_parenthesis,
        do: List.delete_at(tokens, -1),
        else: raise(ArgumentError, message: "Expected ) after ( in not unary expression")

    [hd | tl] =
      Helper.get_list_values(tokens)
      |> Enum.map(fn x ->
        Expression.Function.new(Expression.Name.new("not"), [do_parse_unary_expression(x)])
      end)

    build_and_tree(hd, tl)
  end

  def do_parse_unary_expression(tokens) do
    contains_question_mark? =
      Enum.any?(tokens, fn token -> token.value == "?" and token.type == :name end)

    if contains_question_mark? do
      Parser.parse_expression(tokens)
    else
      Parser.parse_expression([
        %Token{type: :name, value: "?"},
        %Token{type: :eq, value: "="} | tokens
      ])
    end
  end

  defp build_and_tree(hd, []), do: hd

  defp build_and_tree(hd, tl) do
    build_and_tree(
      Expression.BinaryOp.new(
        :and,
        Helper.filter_expression(hd),
        Helper.filter_expression(hd(tl))
      ),
      tl(tl)
    )
  end
end
