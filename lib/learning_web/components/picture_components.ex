defmodule LearningWeb.PictureComponents do
  @moduledoc """
  Draws the pictures described in `Learning.Questions.Explain`.

  The explanation beside each picture says the same thing in words, so the
  pictures are hidden from screen readers.
  """
  use Phoenix.Component

  import LearningWeb.PracticeComponents, only: [clock: 1]

  # Leaves room for labels at both ends of a 320-wide number line
  @left 16
  @width 288
  @base 80

  attr :picture, :any, required: true

  def picture(%{picture: {:line, min, max, from, to}} = assigns) do
    step = if to > from, do: 1, else: -1

    assigns =
      assign(assigns,
        ticks: ticks(min, max),
        hops: for(n <- from..(to - step)//step, do: {x(n, min, max), x(n + step, min, max)}),
        labels: line_labels(min, max, [from, to]),
        from: x(from, min, max),
        to: x(to, min, max),
        middle: (x(from, min, max) + x(to, min, max)) / 2,
        jump: signed(to - from)
      )

    ~H"""
    <svg class="picture" viewBox="0 22 320 106" aria-hidden="true">
      <.axis ticks={@ticks} labels={@labels} />
      <path :for={{a, b} <- @hops} d={arc(a, b, 22)} class="pic-jump" />
      <text :if={@from != @to} x={@middle} y="46" class="pic-jump-label">{@jump}</text>
      <circle cx={@from} cy="80" r="6" class="pic-start" />
      <circle cx={@to} cy="80" r="8" class="pic-end" />
    </svg>
    """
  end

  def picture(%{picture: {:marks, min, max, numbers, answer}} = assigns) do
    assigns =
      assign(assigns,
        ticks: ticks(min, max),
        labels: line_labels(min, max, numbers),
        dots: for(n <- numbers, do: {x(n, min, max), n == answer})
      )

    ~H"""
    <svg class="picture" viewBox="0 64 320 64" aria-hidden="true">
      <.axis ticks={@ticks} labels={@labels} />
      <circle
        :for={{x, answer?} <- @dots}
        cx={x}
        cy="80"
        r={if answer?, do: 9, else: 6}
        class={if answer?, do: "pic-end", else: "pic-start"}
      />
    </svg>
    """
  end

  # Points are evenly spaced, because the jumps can be very different sizes.
  def picture(%{picture: {:jumps, points}} = assigns) do
    sorted = points |> Enum.uniq() |> Enum.sort()
    last = max(length(sorted) - 1, 1)
    place = fn n -> 28 + Enum.find_index(sorted, &(&1 == n)) * 264 / last end

    jumps =
      points
      |> Enum.zip(tl(points))
      |> Enum.map(fn {a, b} ->
        # A jump over another one goes high enough to clear its label.
        height = if over_another?({a, b}, points), do: 88, else: 26

        %{
          height: height,
          path: arc(place.(a), place.(b), height),
          x: (place.(a) + place.(b)) / 2,
          y: @base - height - 6,
          label: signed(b - a)
        }
      end)

    top = @base - 26 - (jumps |> Enum.map(& &1.height) |> Enum.max())

    assigns =
      assign(assigns,
        jumps: jumps,
        labels: for(n <- sorted, do: {place.(n), 106, n, true}),
        ticks: Enum.map(sorted, place),
        end_x: place.(List.last(points)),
        view_box: "0 #{top} 320 #{112 - top}"
      )

    ~H"""
    <svg class="picture" viewBox={@view_box} aria-hidden="true">
      <.axis ticks={@ticks} labels={@labels} />
      <path :for={jump <- @jumps} d={jump.path} class="pic-jump" />
      <text :for={jump <- @jumps} x={jump.x} y={jump.y} class="pic-jump-label">{jump.label}</text>
      <circle cx={@end_x} cy="80" r="8" class="pic-end" />
    </svg>
    """
  end

  def picture(%{picture: {:blocks, numbers}} = assigns) do
    assigns =
      assign(assigns,
        small?: Enum.any?(numbers, &(&1 >= 100)),
        groups:
          for n <- numbers do
            %{number: n, hundreds: div(n, 100), tens: n |> div(10) |> rem(10), ones: rem(n, 10)}
          end
      )

    ~H"""
    <div class={["blocks", @small? && "blocks-small"]} aria-hidden="true">
      <div :for={group <- @groups} class="block-group">
        <div :if={group.hundreds > 0} class="block-row">
          <i :for={_ <- 1..group.hundreds} class="block-hundred"></i>
        </div>
        <div class="block-row">
          <i :for={_ <- 1..group.tens//1} class="block-ten"></i>
          <span :if={group.ones > 0} class="block-ones">
            <i :for={_ <- 1..group.ones} class="block-one"></i>
          </span>
        </div>
        <strong>{group.number}</strong>
      </div>
    </div>
    """
  end

  def picture(%{picture: {:coins, _values}} = assigns) do
    ~H"""
    <div class="coins" aria-hidden="true">
      <span :for={value <- elem(@picture, 1)} class={"coin coin-#{value}"}>{value}¢</span>
    </div>
    """
  end

  def picture(%{picture: {:clock, _hour, _minute}} = assigns) do
    ~H"""
    <div aria-hidden="true">
      <.clock hour={elem(@picture, 1)} minute={elem(@picture, 2)} />
    </div>
    """
  end

  def picture(%{picture: {:shape, "circle"}} = assigns) do
    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 160 120" aria-hidden="true">
      <circle cx="80" cy="60" r="48" class="pic-shape" />
    </svg>
    """
  end

  def picture(%{picture: {:shape, name}} = assigns) do
    assigns = assign(assigns, corners: corners(name))

    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 160 120" aria-hidden="true">
      <polygon points={Enum.map_join(@corners, " ", fn {x, y} -> "#{x},#{y}" end)} class="pic-shape" />
      <circle :for={{x, y} <- @corners} cx={x} cy={y} r="7" class="pic-end" />
    </svg>
    """
  end

  def picture(%{picture: {:emoji, _text}} = assigns) do
    ~H"""
    <div class="picture-emoji" aria-hidden="true">{elem(@picture, 1)}</div>
    """
  end

  def picture(assigns), do: ~H""

  attr :ticks, :list, required: true
  attr :labels, :list, required: true

  defp axis(assigns) do
    ~H"""
    <line x1="4" y1="80" x2="316" y2="80" class="pic-axis" />
    <line :for={x <- @ticks} x1={x} y1="74" x2={x} y2="86" class="pic-axis" />
    <text :for={{x, y, n, bold?} <- @labels} x={x} y={y} class={["pic-label", bold? && "pic-bold"]}>
      {n}
    </text>
    """
  end

  defp corners("triangle"), do: [{80, 14}, {136, 106}, {24, 106}]
  defp corners("square"), do: [{34, 14}, {126, 14}, {126, 106}, {34, 106}]
  defp corners("rectangle"), do: [{12, 28}, {148, 28}, {148, 96}, {12, 96}]

  defp x(n, min, max), do: @left + (n - min) * @width / (max - min)
  defp ticks(min, max), do: for(n <- min..max, do: x(n, min, max))

  # On a crowded line, labels every fifth number that isn't next to a bold one.
  defp line_labels(min, max, bold) do
    for n <- min..max,
        n in bold or max - min <= 10 or
          (rem(n, 5) == 0 and Enum.all?(bold, &(abs(&1 - n) > 1))),
        do: {x(n, min, max), label_y(n, max - min, bold), n, n in bold}
  end

  # Neighbors on a crowded line take turns on a lower row, so they don't touch.
  defp label_y(n, length, bold) do
    run = n |> Stream.iterate(&(&1 - 1)) |> Enum.take_while(&(&1 in bold)) |> length()
    if length > 10 and run > 0 and rem(run, 2) == 0, do: 122, else: 106
  end

  defp over_another?({a, b}, points) do
    inside = Enum.any?(points, &(&1 > min(a, b) and &1 < max(a, b)))
    inside or (b < a and Enum.count(points, &(&1 == b)) > 1)
  end

  # A curve that peaks `height` above the line
  defp arc(a, b, height),
    do: "M #{a} #{@base} Q #{(a + b) / 2} #{@base - height * 2} #{b} #{@base}"

  defp signed(n) when n > 0, do: "+#{n}"
  defp signed(n), do: "−#{abs(n)}"
end
