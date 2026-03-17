defmodule JidoTest.ExecResultStructTest do
  use JidoTest.ActionCase, async: false

  alias Jido.Action.{ContentPart, Result}
  alias Jido.Exec

  @moduletag capture_log: true

  describe "Exec.run with %Result{}" do
    test "action returning {:ok, %Result{}} passes through with validated data" do
      defmodule ResultAction do
        use Jido.Action, name: "result_action"

        def run(_params, _context) do
          {:ok, %Result{data: %{answer: 42}, content: [ContentPart.text("hello")]}}
        end
      end

      assert {:ok,
              %Result{data: %{answer: 42}, content: [%ContentPart{type: :text, text: "hello"}]}} =
               Exec.run(ResultAction, %{}, %{})
    end

    test "action returning {:ok, %Result{}} validates data against output schema" do
      defmodule ResultWithSchemaAction do
        use Jido.Action,
          name: "result_with_schema",
          output_schema: [
            name: [type: :string, required: true]
          ]

        def run(_params, _context) do
          {:ok, %Result{data: %{name: "test"}, effects: [:some_effect]}}
        end
      end

      assert {:ok, %Result{data: %{name: "test"}, effects: [:some_effect]}} =
               Exec.run(ResultWithSchemaAction, %{}, %{})
    end

    test "action returning {:ok, %Result{}} with invalid data fails validation" do
      defmodule ResultBadSchemaAction do
        use Jido.Action,
          name: "result_bad_schema",
          output_schema: [
            name: [type: :string, required: true]
          ]

        def run(_params, _context) do
          {:ok, %Result{data: %{wrong_field: "test"}}}
        end
      end

      assert {:error, _} = Exec.run(ResultBadSchemaAction, %{}, %{})
    end
  end
end
