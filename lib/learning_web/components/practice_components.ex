defmodule LearningWeb.PracticeComponents do
  @moduledoc "Pieces shared by the game, the math check and the parent pages."
  use Phoenix.Component

  @skills %{
    "authors_purpose" => "Author's purpose",
    "comparing" => "Comparing numbers",
    "time" => "Telling time",
    "length" => "Measuring length",
    "counting_objects" => "Counting objects",
    "positions" => "First to fifth",
    "measurement" => "Measuring",
    "data" => "Charts and graphs",
    "sounds" => "Sounds in words",
    "phonics" => "Reading words",
    "word_parts" => "Word parts",
    "sentences" => "Finishing sentences",
    "facts" => "Facts and information"
  }

  @mistakes %{
    "counting_slip" => "often off by one",
    "forgot_to_carry" => "forgot to carry the ten",
    "forgot_to_borrow" => "forgot to borrow a ten",
    "flipped_digits" => "took the smaller digit from the larger one",
    "wrong_operation" => "added instead of subtracting, or the other way round",
    "wrong_place" => "mixed up ones, tens or hundreds",
    "wrong_direction" => "went the wrong way, such as less instead of more",
    "mixed_up_hands" => "mixed up the clock hands",
    "wrong_hour" => "read the wrong hour",
    "mixed_up_coins" => "mixed up what coins are worth",
    "counted_coins" => "counted the coins, not their value",
    "mixed_up_parts" => "mixed up halves, thirds and fourths",
    "uneven_parts" => "picked parts that aren't equal",
    "half_perimeter" => "didn't add all 4 sides",
    "wrong_row" => "read the wrong row of a chart",
    "skipped_step" => "stopped after the first step"
  }

  def skill_label(skill),
    do: @skills[skill] || skill |> String.replace("_", " ") |> String.capitalize()

  def mistake_label(mistake), do: @mistakes[mistake]

  def grade_label("kindergarten"), do: "Kindergarten"
  def grade_label("first"), do: "1st Grade"
  def grade_label("second"), do: "2nd Grade"
  def grade_label(_), do: ""

  def subject_label("math"), do: "🔢 Math"
  def subject_label("reading"), do: "📖 Reading"
  def subject_label("words"), do: "📝 Words"
  def subject_label(_), do: ""

  attr :say, :list, required: true, doc: "what to say, then any answers to say after it"
  attr :label, :string, required: true

  def read_aloud(assigns) do
    ~H"""
    <button type="button" class="read-aloud" data-say={Jason.encode!(@say)} aria-label={@label}>
      <span aria-hidden="true">🔊</span>
    </button>
    """
  end

  attr :question, :map, required: true

  @doc """
  Says what to do in a question that needs a voice: hear a word or a story.
  If the device can't talk, it asks a grown-up to.
  """
  def listen_note(assigns) do
    ~H"""
    <p :if={@question[:read_passages]} class="note speech-only">Tap 🔊 and listen.</p>
    <p :if={@question[:read_passages]} class="note no-speech-only">
      Grown-ups: this device can't read aloud. Read the words in the box to your child.
    </p>
    <p :if={@question[:say_word]} class="note no-speech-only">
      Grown-ups: this device can't read aloud. Say the word "{@question.say_word}" for your child.
    </p>
    """
  end

  attr :status, :atom, required: true

  def status_pill(assigns) do
    ~H"""
    <span class={"status-pill status-#{@status}"}>{status_label(@status)}</span>
    """
  end

  defp status_label(:solid), do: "✓ Solid"
  defp status_label(:shaky), do: "! Shaky"
  defp status_label(:unsure), do: "? Not sure yet"

  attr :hour, :integer, required: true
  attr :minute, :integer, required: true

  def clock(assigns) do
    assigns =
      assign(assigns,
        hour_angle: rem(assigns.hour, 12) * 30 + assigns.minute / 2,
        minute_angle: assigns.minute * 6
      )

    ~H"""
    <svg class="clock" viewBox="0 0 200 200" role="img" aria-label="A clock with two hands">
      <circle cx="100" cy="100" r="94" fill="white" stroke="#333" stroke-width="6" />
      <line
        :for={tick <- 0..59}
        x1="100"
        y1="10"
        x2="100"
        y2={if rem(tick, 5) == 0, do: 20, else: 14}
        stroke="#888"
        stroke-width="2"
        transform={"rotate(#{tick * 6} 100 100)"}
      />
      <text
        :for={n <- 1..12}
        x={100 + 68 * :math.sin(n * :math.pi() / 6)}
        y={100 - 68 * :math.cos(n * :math.pi() / 6)}
        text-anchor="middle"
        dominant-baseline="central"
        font-size="20"
        font-weight="700"
        fill="#333"
      >
        {n}
      </text>
      <line
        x1="100"
        y1="100"
        x2="100"
        y2="66"
        stroke="#E85555"
        stroke-width="9"
        stroke-linecap="round"
        transform={"rotate(#{@hour_angle} 100 100)"}
      />
      <line
        x1="100"
        y1="100"
        x2="100"
        y2="50"
        stroke="#3A7BD5"
        stroke-width="5"
        stroke-linecap="round"
        transform={"rotate(#{@minute_angle} 100 100)"}
      />
      <circle cx="100" cy="100" r="6" fill="#333" />
    </svg>
    """
  end
end
