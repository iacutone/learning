defmodule Learning.FailingMailAdapter do
  @moduledoc "A mail adapter that fails the way Amazon SES does. Not for async tests."
  use Swoosh.Adapter

  def use_for_test do
    config = Application.get_env(:learning, Learning.Mailer)
    Application.put_env(:learning, Learning.Mailer, adapter: __MODULE__)
    ExUnit.Callbacks.on_exit(fn -> Application.put_env(:learning, Learning.Mailer, config) end)
  end

  @impl true
  def deliver(%{to: [{_, address}]}, _config),
    do: {:error, %{code: "MessageRejected", message: "#{address} is not verified."}}
end
