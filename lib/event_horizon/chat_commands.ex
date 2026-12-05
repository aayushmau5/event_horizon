defmodule EventHorizon.ChatCommands do
  @moduledoc """
  Parses chat input into a plain message or a slash command.

  Supported commands: `/nick <name>`, `/me <action>` and `/shrug [text]`.
  `/me` only accepts the preset `actions/0`.
  """

  @actions [
    "waves",
    "lurks",
    "claps",
    "high-fives everyone",
    "grabs a coffee",
    "is vibing to the jukebox",
    "is reading the blog"
  ]
  @nick_pattern ~r/\A[A-Za-z0-9_-]{1,12}\z/
  @reserved_nick "aayush"
  @shrug "¯\\_(ツ)_/¯"

  @type result ::
          {:message, String.t()}
          | {:nick, String.t()}
          | {:me, String.t()}
          | {:error, String.t()}

  def actions, do: @actions

  @spec parse(String.t()) :: result()
  def parse("/" <> rest) do
    {name, arg} = split(rest)
    command(name, arg)
  end

  def parse(text), do: {:message, text}

  @spec valid_nick?(term()) :: boolean()
  def valid_nick?(name) when is_binary(name), do: match?({:nick, _}, nick(name))
  def valid_nick?(_name), do: false

  defp split(rest) do
    case String.split(rest, ~r/\s+/, parts: 2) do
      [name, arg] -> {String.downcase(name), String.trim(arg)}
      [name] -> {String.downcase(name), ""}
    end
  end

  defp command("nick", name), do: nick(name)

  defp command("me", action) do
    if action in @actions,
      do: {:me, action},
      else: {:error, "Pick an action from the /me row"}
  end

  defp command("shrug", ""), do: {:message, @shrug}
  defp command("shrug", text), do: {:message, text <> " " <> @shrug}
  defp command(_name, _arg), do: {:error, "Unknown command. Try the buttons above the input"}

  defp nick(name) do
    cond do
      not Regex.match?(@nick_pattern, name) ->
        {:error, "Names are 1-12 letters, digits, _ or -"}

      String.contains?(String.downcase(name), @reserved_nick) ->
        {:error, "That name is taken"}

      true ->
        {:nick, name}
    end
  end
end
