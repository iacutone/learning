defmodule LearningWeb.AnswerComponents do
  @moduledoc """
  The question and answer buttons shared by the math check and practice.

  Answers have letters and may be pictures, as on the Star test. Some questions
  have several right answers, so children pick them all and then tap Done.
  """
  use Phoenix.Component

  import LearningWeb.PictureComponents

  @colors ~w(answer-red answer-blue answer-green answer-purple)

  @doc "Picks an answer to a pick-all question, or takes it back."
  def toggle(picks, option),
    do: if(option in picks, do: List.delete(picks, option), else: [option | picks])

  attr :text, :string, required: true

  @doc "A question, with the words that are easy to miss in bold."
  def question_text(assigns) do
    parts = Regex.split(~r/(?<=^Pick )all|(?<= is )false/, assigns.text, include_captures: true)
    assigns = assign(assigns, parts: parts)

    ~H"""
    <div class="question-text">
      <span :for={part <- @parts} class={part in ~w(all false) && "must-see"}>{part}</span>
    </div>
    """
  end

  attr :question, :map, required: true
  attr :picks, :list, required: true
  slot :inner_block

  def answers(assigns) do
    question = assigns.question

    assigns =
      assign(assigns,
        multiple: question[:multiple] == true,
        pictures: question[:option_pictures],
        # Letters would clash with answers that are letters, such as "Pencil B".
        letters?: not Enum.all?(question.options, &(&1 =~ ~r/^[A-D]$/)),
        options: Enum.zip([question.options, ~w(A B C D), @colors])
      )

    ~H"""
    <div class="answers">
      <button
        :for={{option, letter, color} <- @options}
        phx-click={if @multiple, do: "toggle", else: "answer"}
        phx-value-answer={option}
        phx-value-position={@question.position}
        aria-pressed={@multiple && to_string(option in @picks)}
        aria-label={@pictures && option}
        class={["answer-btn", color, option in @picks && "answer-picked"]}
      >
        <span :if={@letters?} class="answer-letter" aria-hidden="true">
          {if option in @picks, do: "✓", else: letter}
        </span>
        <span :if={@pictures} class="answer-picture"><.picture picture={@pictures[option]} /></span>
        <span :if={!@pictures}>{option}</span>
      </button>
      {render_slot(@inner_block)}
    </div>
    <div :if={@multiple} class="picks-row">
      <span class="note">Pick at least 2.</span>
      <button phx-click="submit_picks" disabled={length(@picks) < 2} class="btn btn-green">
        Done
      </button>
    </div>
    """
  end
end
