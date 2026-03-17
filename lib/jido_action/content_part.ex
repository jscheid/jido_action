defmodule Jido.Action.ContentPart do
  @moduledoc """
  A multimodal content block for LLM-facing data.

  Represents text, images, files, and other content types that flow from action
  results to LLM tool result messages. Mirrors `ReqLLM.Message.ContentPart` fields
  but lives in jido_action so all packages can reference it without depending on ReqLLM.

  ## Examples

      iex> Jido.Action.ContentPart.text("Hello world")
      %Jido.Action.ContentPart{type: :text, text: "Hello world"}

      iex> Jido.Action.ContentPart.image(<<0, 1, 2>>, "image/png")
      %Jido.Action.ContentPart{type: :image, data: <<0, 1, 2>>, media_type: "image/png"}
  """

  @type content_type :: :text | :image_url | :image | :file | :thinking

  @type t :: %__MODULE__{
          type: content_type(),
          text: String.t() | nil,
          url: String.t() | nil,
          data: binary() | nil,
          media_type: String.t() | nil,
          filename: String.t() | nil,
          metadata: map()
        }

  defstruct type: :text,
            text: nil,
            url: nil,
            data: nil,
            media_type: nil,
            filename: nil,
            metadata: %{}

  @doc "Creates a text content part."
  @spec text(String.t()) :: t()
  def text(content), do: %__MODULE__{type: :text, text: content}

  @doc "Creates a text content part with metadata."
  @spec text(String.t(), map()) :: t()
  def text(content, metadata), do: %__MODULE__{type: :text, text: content, metadata: metadata}

  @doc "Creates an image content part from binary data."
  @spec image(binary(), String.t()) :: t()
  def image(data, media_type \\ "image/png"),
    do: %__MODULE__{type: :image, data: data, media_type: media_type}

  @doc "Creates an image content part with metadata."
  @spec image(binary(), String.t(), map()) :: t()
  def image(data, media_type, metadata),
    do: %__MODULE__{type: :image, data: data, media_type: media_type, metadata: metadata}

  @doc "Creates an image URL content part."
  @spec image_url(String.t()) :: t()
  def image_url(url), do: %__MODULE__{type: :image_url, url: url}

  @doc "Creates an image URL content part with metadata."
  @spec image_url(String.t(), map()) :: t()
  def image_url(url, metadata), do: %__MODULE__{type: :image_url, url: url, metadata: metadata}

  @doc "Creates a thinking/reasoning content part."
  @spec thinking(String.t()) :: t()
  def thinking(content), do: %__MODULE__{type: :thinking, text: content}

  @doc "Creates a thinking content part with metadata."
  @spec thinking(String.t(), map()) :: t()
  def thinking(content, metadata),
    do: %__MODULE__{type: :thinking, text: content, metadata: metadata}

  @doc "Creates a file content part."
  @spec file(binary(), String.t(), String.t()) :: t()
  def file(data, filename, media_type \\ "application/octet-stream"),
    do: %__MODULE__{type: :file, data: data, filename: filename, media_type: media_type}
end

defimpl Jason.Encoder, for: Jido.Action.ContentPart do
  @doc """
  Encodes a ContentPart to JSON for logging and audit purposes.

  The `data` field (which may contain raw image/file binary) is replaced
  with a size descriptor to avoid bloating logs. Crash recovery uses
  `:erlang.term_to_binary` which preserves the raw binary natively.
  """
  def encode(cp, opts) do
    map = %{
      type: cp.type,
      text: cp.text,
      url: cp.url,
      data: summarize_data(cp.data),
      media_type: cp.media_type,
      filename: cp.filename,
      metadata: cp.metadata
    }

    Jason.Encode.map(map, opts)
  end

  defp summarize_data(nil), do: nil

  defp summarize_data(data) when is_binary(data) do
    size = byte_size(data)

    cond do
      size < 1024 -> "<binary #{size}B>"
      size < 1_048_576 -> "<binary #{div(size, 1024)}KB>"
      true -> "<binary #{Float.round(size / 1_048_576, 1)}MB>"
    end
  end
end
