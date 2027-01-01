defmodule FeelEx.Lexer.States do
  def start_state do
    :state_0
  end

  def bad_state do
    :state_bad
  end

  def error_state do
    :state_error
  end

  def states do
    [
      :state_0,
      :state_1,
      :state_2,
      :state_3,
      :state_4,
      :state_5,
      :state_6,
      :state_7,
      :state_8,
      :state_9,
      :state_10,
      :state_11,
      :state_12,
      :state_13,
      :state_14,
      :state_15,
      :state_16,
      :state_17,
      :state_18,
      :state_19,
      :state_20,
      :state_21,
      :state_22
    ]
  end

  def final_states do
    [
      :state_1,
      :state_2,
      :state_3,
      :state_4,
      :state_5,
      :state_6,
      :state_9,
      :state_10,
      :state_11,
      :state_12,
      :state_14,
      :state_15,
      :state_16,
      :state_17,
      :state_18,
      :state_19,
      :state_20
    ]
  end

  def states_excluding_error_state do
    states() -- [error_state()]
  end

  # Inside strings and comments every character is accepted,
  # apart from the ones that end or escape them.
  def transition_table do
    types = Map.keys(explicit_transitions()) ++ [:other]

    Map.new(types, fn type ->
      row = Map.get(explicit_transitions(), type, [])
      {type, Keyword.merge(open_ended_transitions(type), row)}
    end)
  end

  defp open_ended_transitions(type) do
    [
      state_5: if(type != :line_feed, do: :state_5),
      state_7: if(type != :asterisk, do: :state_7),
      state_8: if(type not in [:asterisk, :forward_slash], do: :state_7),
      state_13: if(type not in [:quote, :back_slash], do: :state_13),
      state_22: :state_13
    ]
    |> Enum.reject(fn {_state, next} -> is_nil(next) end)
  end

  defp explicit_transitions do
    %{
      dot: [
        state_0: :state_3,
        state_3: :state_20,
        state_1: :state_21
      ],
      digit: [
        state_0: :state_1,
        state_1: :state_1,
        state_2: :state_2,
        state_3: :state_2,
        state_21: :state_2
      ],
      back_slash: [
        state_13: :state_22
      ],
      forward_slash: [
        state_0: :state_4,
        state_4: :state_5,
        state_8: :state_9
      ],
      line_feed: [
        state_5: :state_6
      ],
      asterisk: [
        state_0: :state_12,
        state_4: :state_7,
        state_7: :state_8,
        state_8: :state_8,
        state_12: :state_19
      ],
      question_mark: [
        state_0: :state_10,
        state_10: :state_11,
        state_11: :state_11
      ],
      capital_a_to_z: [
        state_10: :state_11,
        state_11: :state_11
      ],
      underscore: [
        state_11: :state_11
      ],
      small_a_to_z: [
        state_0: :state_10,
        state_10: :state_11,
        state_11: :state_11
      ],
      space: [],
      plus: [
        state_0: :state_12
      ],
      at: [
        state_0: :state_12
      ],
      opening_brace: [
        state_0: :state_12
      ],
      colon: [
        state_0: :state_12
      ],
      closing_brace: [
        state_0: :state_12
      ],
      minus: [
        state_0: :state_12
      ],
      quote: [
        state_0: :state_13,
        state_13: :state_14
      ],
      less_than: [
        state_0: :state_15
      ],
      greater_than: [
        state_0: :state_15
      ],
      exclamation: [
        state_0: :state_15
      ],
      equal: [
        state_0: :state_17,
        state_15: :state_16
      ],
      left_parenthesis: [
        state_0: :state_18
      ],
      right_parenthesis: [
        state_0: :state_18
      ],
      left_square_bracket: [
        state_0: :state_18
      ],
      right_square_bracket: [
        state_0: :state_18
      ],
      comma: [
        state_0: :state_18
      ]
    }
  end
end
