defmodule Jido.Action.Result do
  @moduledoc """
  A success-only container for action results with explicit channels.

  Separates action output into three concerns:

  - `data` — validated result map, applied to agent state
  - `effects` — state operations (directives, mutations), processed by the effect policy
  - `content` — LLM-facing content blocks, bypasses the effect policy

  Actions opt in by returning `{:ok, %Result{}}` instead of `{:ok, map()}`.
  Errors remain `{:error, reason}` tuples.

  ## Examples

      iex> alias Jido.Action.{Result, ContentPart}
      iex> %Result{data: %{exit_code: 0}, content: [ContentPart.image(<<1>>, "image/png")]}
      %Jido.Action.Result{data: %{exit_code: 0}, effects: [], content: [%Jido.Action.ContentPart{type: :image, data: <<1>>, media_type: "image/png"}]}
  """

  alias Jido.Action.ContentPart

  @type t :: %__MODULE__{
          data: map(),
          effects: [term()],
          content: [ContentPart.t()]
        }

  @derive Jason.Encoder
  defstruct data: %{},
            effects: [],
            content: []

  @doc """
  Creates a Result from a keyword list or map.

  ## Examples

      iex> Result.new(data: %{answer: 42}, effects: [:log_result])
      %Result{data: %{answer: 42}, effects: [:log_result], content: []}
  """
  @spec new(keyword() | map()) :: t()
  def new(attrs) when is_list(attrs) do
    struct(__MODULE__, attrs)
  end

  def new(attrs) when is_map(attrs) do
    struct(__MODULE__, attrs)
  end
end
