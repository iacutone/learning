defmodule Learning.MailerTest do
  use ExUnit.Case, async: true

  # Production sends through Amazon SES, which the test adapter never touches.
  # Building the email fails if a package the adapter needs is missing.
  test "the Amazon SES adapter can build an email" do
    email =
      Swoosh.Email.new(
        to: "parent@example.com",
        from: {"Learning", "noreply@example.com"},
        subject: "Hello",
        text_body: "Hello",
        html_body: "<p>Hello</p>"
      )

    assert Swoosh.Adapters.SMTP.Helpers.body(email, []) =~ "Subject: Hello"
  end
end
