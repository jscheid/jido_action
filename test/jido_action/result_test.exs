defmodule JidoTest.Action.ResultTest do
  use ExUnit.Case, async: true

  alias Jido.Action.ContentPart
  alias Jido.Action.Result

  describe "struct" do
    test "defaults" do
      r = %Result{}
      assert r.data == %{}
      assert r.effects == []
      assert r.content == []
    end

    test "accepts all fields" do
      cp = ContentPart.text("hello")

      r = %Result{
        data: %{key: "value"},
        effects: [:some_effect],
        content: [cp]
      }

      assert r.data == %{key: "value"}
      assert r.effects == [:some_effect]
      assert r.content == [cp]
    end
  end

  describe "new/1" do
    test "creates result from keyword list" do
      r = Result.new(data: %{x: 1})
      assert %Result{data: %{x: 1}, effects: [], content: []} = r
    end

    test "creates result from map" do
      r = Result.new(%{data: %{x: 1}, effects: [:eff]})
      assert %Result{data: %{x: 1}, effects: [:eff]} = r
    end
  end
end
