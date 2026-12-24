defmodule FeelEx.Lexer.States do
  @moduledoc """
  States and transitions of the finite state machine used by `FeelEx.Lexer`.

  The lexer starts each token in `start_state/0` and follows `transition_table/0`
  one character at a time. When there is no transition for a character, it goes back
  to the last final state it visited. That state determines the type of the token.

  | State | Final | Meaning |
  |---|---|---|
  | `:state_0` | no | start of a token |
  | `:state_1` | yes | integer |
  | `:state_2` | yes | decimal number |
  | `:state_3` | yes | `.` |
  | `:state_4` | yes | `/` |
  | `:state_5` | no | inside a single line comment |
  | `:state_6` | yes | single line comment, ended by a line feed |
  | `:state_7` | no | inside a multiline comment |
  | `:state_8` | no | `*` inside a multiline comment, which may be closing it |
  | `:state_9` | yes | closed multiline comment |
  | `:state_10` | yes | name with one character |
  | `:state_11` | yes | name or keyword with more than one character |
  | `:state_12` | yes | one of `*`, `+`, `-`, `@`, `:`, `{`, `}` |
  | `:state_13` | no | inside a string |
  | `:state_14` | yes | closed string |
  | `:state_15` | yes | `<`, `>` or `!` |
  | `:state_16` | yes | `<=`, `>=` or `!=` |
  | `:state_17` | yes | `=` |
  | `:state_18` | yes | one of `(`, `)`, `[`, `]`, `,` |
  | `:state_19` | yes | `**` |
  | `:state_20` | yes | `..` |
  | `:state_21` | no | integer followed by `.`, which needs a digit to become a decimal |
  | `:state_22` | no | backslash inside a string |
  | `:state_23` | no | escaped quote inside a string |
  """
  require Logger

  @doc """
  State in which the lexer starts reading each token.
  """
  @spec start_state() :: atom()
  def start_state do
    Logger.info("Setting start state")
    :state_0
  end

  @doc """
  Marks the bottom of the lexer's stack of visited states. Going back this far means that no
  token was recognised.
  """
  @spec bad_state() :: atom()
  def bad_state do
    Logger.info("Setting bad state")
    :state_bad
  end

  @doc """
  State entered when the transition table has no entry for the current state and character.
  """
  @spec error_state() :: atom()
  def error_state do
    Logger.info("Setting error state")
    :state_error
  end

  @doc """
  All the numbered states. The bad and error states are not included.
  """
  @spec states() :: [atom()]
  def states do
    Logger.info("Setting states")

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
      :state_22,
      :state_23
    ]
  end

  @doc """
  States in which the characters read so far form a complete token.
  """
  @spec final_states() :: [atom()]
  def final_states do
    Logger.info("Setting final states")

    [
      :state_1,
      :state_2,
      :state_3,
      :state_4,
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

  @doc """
  States from which the lexer can read another character.
  """
  @spec states_excluding_error_state() :: [atom()]
  def states_excluding_error_state do
    Logger.info("Setting states excluding error state")
    states() -- [error_state()]
  end

  @doc """
  Maps each kind of character to a keyword list of `current_state: next_state` entries.
  """
  @spec transition_table() :: %{atom() => keyword(atom())}
  def transition_table do
    Logger.info("Setting transition table")

    %{
      dot: [
        state_0: :state_3,
        state_3: :state_20,
        state_1: :state_21,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      digit: [
        state_0: :state_1,
        state_1: :state_1,
        state_2: :state_2,
        state_3: :state_2,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_21: :state_2,
        state_22: :state_13,
        state_23: :state_13
      ],
      back_slash: [
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_22,
        state_22: :state_22
      ],
      forward_slash: [
        state_0: :state_4,
        state_4: :state_5,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_9,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      line_feed: [
        state_5: :state_6,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      asterisk: [
        state_0: :state_12,
        state_4: :state_7,
        state_5: :state_5,
        state_7: :state_8,
        state_8: :state_8,
        state_12: :state_19,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      question_mark: [
        state_0: :state_10,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_10: :state_11,
        state_11: :state_11,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      capital_a_to_z: [
        state_5: :state_5,
        state_8: :state_7,
        state_10: :state_11,
        state_11: :state_11,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      underscore: [
        state_5: :state_5,
        state_7: :state_7,
        state_11: :state_11,
        state_22: :state_13,
        state_23: :state_13
      ],
      small_a_to_z: [
        state_0: :state_10,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_10: :state_11,
        state_11: :state_11,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      space: [
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      plus: [
        state_0: :state_12,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      at: [
        state_0: :state_12,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      opening_brace: [
        state_0: :state_12,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      colon: [
        state_0: :state_12,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      closing_brace: [
        state_0: :state_12,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      minus: [
        state_0: :state_12,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      quote: [
        state_0: :state_13,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_14,
        state_22: :state_23
      ],
      less_than: [
        state_0: :state_15,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      greater_than: [
        state_0: :state_15,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      exclamation: [
        state_0: :state_15,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      equal: [
        state_0: :state_17,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_15: :state_16,
        state_22: :state_13,
        state_23: :state_13
      ],
      left_parenthesis: [
        state_0: :state_18,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      right_parenthesis: [
        state_0: :state_18,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      left_square_bracket: [
        state_0: :state_18,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      right_square_bracket: [
        state_0: :state_18,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ],
      comma: [
        state_0: :state_18,
        state_5: :state_5,
        state_7: :state_7,
        state_8: :state_7,
        state_13: :state_13,
        state_22: :state_13,
        state_23: :state_13
      ]
    }
  end
end
