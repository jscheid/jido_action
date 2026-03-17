defmodule JidoTest.Action.ContentPartTest do
  use ExUnit.Case, async: true

  alias Jido.Action.ContentPart

  describe "struct" do
    test "defaults" do
      cp = %ContentPart{}
      assert cp.type == :text
      assert cp.text == nil
      assert cp.url == nil
      assert cp.data == nil
      assert cp.media_type == nil
      assert cp.filename == nil
      assert cp.metadata == %{}
    end
  end

  describe "text/1" do
    test "creates text content part" do
      cp = ContentPart.text("hello")
      assert %ContentPart{type: :text, text: "hello", metadata: %{}} = cp
    end
  end

  describe "text/2" do
    test "creates text content part with metadata" do
      cp = ContentPart.text("hello", %{source: "test"})
      assert %ContentPart{type: :text, text: "hello", metadata: %{source: "test"}} = cp
    end
  end

  describe "image/2" do
    test "creates image with default media type" do
      cp = ContentPart.image(<<0, 1, 2>>)
      assert %ContentPart{type: :image, data: <<0, 1, 2>>, media_type: "image/png"} = cp
    end

    test "creates image with explicit media type" do
      cp = ContentPart.image(<<0, 1, 2>>, "image/jpeg")
      assert %ContentPart{type: :image, data: <<0, 1, 2>>, media_type: "image/jpeg"} = cp
    end
  end

  describe "image/3" do
    test "creates image with metadata" do
      cp = ContentPart.image(<<0, 1, 2>>, "image/png", %{width: 100})

      assert %ContentPart{
               type: :image,
               data: <<0, 1, 2>>,
               media_type: "image/png",
               metadata: %{width: 100}
             } = cp
    end
  end

  describe "image_url/1" do
    test "creates image_url content part" do
      cp = ContentPart.image_url("https://example.com/img.png")
      assert %ContentPart{type: :image_url, url: "https://example.com/img.png"} = cp
    end
  end

  describe "image_url/2" do
    test "creates image_url with metadata" do
      cp = ContentPart.image_url("https://example.com/img.png", %{alt: "pic"})

      assert %ContentPart{
               type: :image_url,
               url: "https://example.com/img.png",
               metadata: %{alt: "pic"}
             } = cp
    end
  end

  describe "thinking/1" do
    test "creates thinking content part" do
      cp = ContentPart.thinking("reasoning step")
      assert %ContentPart{type: :thinking, text: "reasoning step"} = cp
    end
  end

  describe "thinking/2" do
    test "creates thinking with metadata" do
      cp = ContentPart.thinking("step", %{depth: 1})
      assert %ContentPart{type: :thinking, text: "step", metadata: %{depth: 1}} = cp
    end
  end

  describe "file/3" do
    test "creates file with default media type" do
      cp = ContentPart.file(<<1, 2, 3>>, "data.bin")

      assert %ContentPart{
               type: :file,
               data: <<1, 2, 3>>,
               filename: "data.bin",
               media_type: "application/octet-stream"
             } = cp
    end

    test "creates file with explicit media type" do
      cp = ContentPart.file(<<1, 2, 3>>, "data.csv", "text/csv")

      assert %ContentPart{
               type: :file,
               data: <<1, 2, 3>>,
               filename: "data.csv",
               media_type: "text/csv"
             } = cp
    end
  end

  describe "Jason.Encoder" do
    test "encodes text content part without data" do
      cp = ContentPart.text("hello")
      json = Jason.encode!(cp)
      decoded = Jason.decode!(json)

      assert decoded["type"] == "text"
      assert decoded["text"] == "hello"
      assert decoded["data"] == nil
    end

    test "summarizes binary data as size descriptor" do
      # Small binary
      cp = ContentPart.image(<<0, 1, 2>>, "image/png")
      json = Jason.encode!(cp)
      decoded = Jason.decode!(json)

      assert decoded["type"] == "image"
      assert decoded["media_type"] == "image/png"
      assert decoded["data"] == "<binary 3B>"
    end

    test "summarizes KB-sized binary" do
      cp = ContentPart.image(:crypto.strong_rand_bytes(2048), "image/jpeg")
      decoded = Jason.decode!(Jason.encode!(cp))

      assert decoded["data"] == "<binary 2KB>"
    end

    test "summarizes MB-sized binary" do
      cp = ContentPart.image(:crypto.strong_rand_bytes(2_097_152), "image/png")
      decoded = Jason.decode!(Jason.encode!(cp))

      assert decoded["data"] == "<binary 2.0MB>"
    end

    test "preserves all non-data fields" do
      cp = ContentPart.image(<<1>>, "image/png", %{width: 100})
      decoded = Jason.decode!(Jason.encode!(cp))

      assert decoded["type"] == "image"
      assert decoded["media_type"] == "image/png"
      assert decoded["metadata"] == %{"width" => 100}
      assert decoded["text"] == nil
      assert decoded["url"] == nil
      assert decoded["filename"] == nil
    end
  end
end
