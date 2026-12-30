defmodule LearningWeb.AnswerComponents do
  @moduledoc """
  The question and answer buttons shared by the math check and practice.

  Answers have letters and may be pictures, as on the Star test. Some questions
  have several right answers, so children pick them all and then tap Done.
  """
  use Phoenix.Component

  import LearningWeb.PictureComponents

  alias Learning.Questions

  @colors ~w(answer-red answer-blue answer-green answer-purple)

  @doc """
  What a child has picked so far in a question with several parts.

  Pick-all questions keep a list. Sorting questions keep the detail that was
  tapped last and the bin each one is in.
  """
  def new_picks(%{bins: _}), do: %{chosen: nil, placed: %{}}
  def new_picks(_question), do: []

  @doc "Updates the picks after a tap. Taps that don't make sense change nothing."
  def tap_pick(picks, "toggle", %{"answer" => option}) when is_list(picks),
    do: if(option in picks, do: List.delete(picks, option), else: [option | picks])

  def tap_pick(%{chosen: chosen} = picks, "choose", %{"answer" => detail}),
    do: %{picks | chosen: if(chosen == detail, do: nil, else: detail)}

  def tap_pick(%{chosen: chosen, placed: placed}, "place", %{"bin" => bin}) when chosen != nil,
    do: %{chosen: nil, placed: Map.put(placed, chosen, bin)}

  def tap_pick(picks, _event, _params), do: picks

  @doc "The finished answer, or nil if there's more to pick."
  def picked_answer(%{multiple: true}, [_, _ | _] = picks), do: Questions.join_answers(picks)

  def picked_answer(%{bins: _, options: options}, %{placed: placed})
      when map_size(placed) == length(options),
      do: Questions.sorted_answer(placed)

  def picked_answer(_question, _picks), do: nil

  attr :passages, :list, required: true
  attr :evidence, :list, default: []

  @doc "The texts a question is about. `evidence` marks the lines that show the answer."
  def passages(assigns) do
    ~H"""
    <div class="passages">
      <div :for={text <- @passages} class={["passage", length(@passages) > 1 && "passage-half"]}>
        <strong :if={text[:title]}>{text.title}</strong>
        <p
          :for={{line, index} <- Enum.with_index(text.lines)}
          class={index in @evidence && "evidence"}
        >
          {line}
        </p>
        <div :if={text[:labels]} class="labeled">
          <span class="labeled-picture" aria-hidden="true">{elem(text.labels, 0)}</span>
          <ul>
            <li :for={label <- elem(text.labels, 1)}>{label}</li>
          </ul>
        </div>
      </div>
    </div>
    """
  end

  attr :bins, :list, required: true
  attr :placed, :map, required: true
  attr :chosen, :string, default: nil
  attr :tappable, :boolean, default: false

  @doc "The bins of a sorting question, with the details placed so far."
  def bins(assigns) do
    ~H"""
    <div class="bins">
      <div :for={bin <- @bins} class={["bin", @chosen && "bin-ready"]}>
        <button :if={@tappable} phx-click="place" phx-value-bin={bin} class="bin-name">{bin}</button>
        <strong :if={!@tappable} class="bin-name">{bin}</strong>
        <%= for {detail, ^bin} <- Enum.sort(@placed) do %>
          <button
            :if={@tappable}
            phx-click="choose"
            phx-value-answer={detail}
            aria-pressed={to_string(detail == @chosen)}
            class={["detail", detail == @chosen && "detail-chosen"]}
          >
            {detail}
          </button>
          <span :if={!@tappable} class="detail">{detail}</span>
        <% end %>
      </div>
    </div>
    """
  end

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
  attr :picks, :any, required: true
  slot :inner_block

  def answers(%{question: %{bins: _}} = assigns) do
    ~H"""
    <p class="note">
      {if @picks.chosen, do: "Now tap where it goes.", else: "Tap one, then tap where it goes."}
    </p>
    <div class="details">
      <button
        :for={detail <- @question.options}
        :if={!@picks.placed[detail]}
        phx-click="choose"
        phx-value-answer={detail}
        aria-pressed={to_string(detail == @picks.chosen)}
        class={["detail", detail == @picks.chosen && "detail-chosen"]}
      >
        {detail}
      </button>
    </div>
    <.bins bins={@question.bins} placed={@picks.placed} chosen={@picks.chosen} tappable />
    <div class="picks-row">
      <button
        phx-click="submit_picks"
        disabled={!picked_answer(@question, @picks)}
        class="btn btn-green"
      >
        Done
      </button>
    </div>
    <div class="answers">{render_slot(@inner_block)}</div>
    """
  end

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
    <div class={["answers", @pictures && "answers-pictures"]}>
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
      <button
        phx-click="submit_picks"
        disabled={!picked_answer(@question, @picks)}
        class="btn btn-green"
      >
        Done
      </button>
    </div>
    """
  end
end
