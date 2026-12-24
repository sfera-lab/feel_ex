# Contributing to FeelEx

## Setup

FeelEx needs Elixir 1.17 or later, since it uses `Duration`. The versions used for development are listed in `.tool-versions`.

```sh
mix deps.get
mix test
```

## Useful commands

| Command | Purpose |
|---|---|
| `mix test` | Run the tests |
| `mix format` | Format the code |
| `mix dialyzer` | Check the type specifications |
| `mix docs` | Generate the documentation in `doc/` |

## How an expression is evaluated

1. `FeelEx.Lexer` splits the expression into tokens, using the state machine in `FeelEx.Lexer.States`.
2. Comment tokens are removed.
3. `FeelEx.Parser` builds a syntax tree from the tokens. Unary tests go through `FeelEx.UnaryParser` instead. The tree nodes are defined in `lib/feel_ex/parser/expression/expression.ex`.
4. `FeelEx.Expression.Evaluator` evaluates the tree against a context and returns a `FeelEx.Value`, or a list of them.

`FeelEx.evaluate/2` and `FeelEx.unary_test/3` in `lib/feel_ex.ex` put these steps together.

## Adding a built-in function

1. Add a public function to `FeelEx.Functions`. It receives and returns `FeelEx.Value` structs, or lists of them. Spaces in the FEEL name become underscores, so `round up(1.5, 0)` calls `round_up/2`. Names can have up to three words.
2. Match on the argument types that the function supports. When no clause matches, the evaluator logs a warning and returns null.
3. Add a `@doc` with examples.
4. Add tests to the matching file in `test/function_tests`.

## Tests

- `test/expression_tests`: language features, such as operators, lists and contexts.
- `test/function_tests`: built-in functions.
- `test/unary_test.exs`: unary tests.
- `test/documentation_test.exs`: examples in the documentation of the internal modules.
- `test/test_helper.exs`: shared assertions, such as `assert_feel_result/3`.
- `test/support/test_fixtures.exs`: shared test data.

## Proposing a change

1. Create a branch from `master`.
2. Make the change, with tests and documentation for new behaviour.
3. Run `mix format` and `mix test`.
4. Open a pull request against `master` and link the related issue. Commit messages usually start with a prefix such as `feat:` or `chore:`.
