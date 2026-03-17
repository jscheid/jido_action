defmodule JidoTest.Exec.ChainResultStructTest do
  use JidoTest.ActionCase, async: false

  alias Jido.Exec.Chain

  @moduletag capture_log: true

  describe "chain with %Result{}" do
    test "merges Result.data into chain params, drops effects and content" do
      defmodule ChainStep1 do
        use Jido.Action, name: "chain_step1"
        def run(_params, _context), do: {:ok, %{step: 1}}
      end

      defmodule ChainStep2 do
        use Jido.Action, name: "chain_step2"

        def run(params, _context) do
          {:ok,
           %Jido.Action.Result{
             data: %{step: 2, prev: params.step},
             effects: [:some_effect],
             content: [Jido.Action.ContentPart.text("ignored")]
           }}
        end
      end

      assert {:ok, %{step: 2, prev: 1}} = Chain.chain([ChainStep1, ChainStep2], %{}, [])
    end
  end
end
