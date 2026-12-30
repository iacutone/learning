defmodule LearningWeb.PictureComponents do
  @moduledoc """
  Draws the pictures described in `Learning.Questions.Explain`.

  They're hidden from screen readers. After a miss, the explanation beside the
  picture says the same thing in words.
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

  def picture(%{picture: {:traded, tens, ones}} = assigns) do
    assigns = assign(assigns, tens: tens, ones: ones)

    ~H"""
    <div class="blocks" aria-hidden="true">
      <div class="block-group">
        <div class="block-row"><i :for={_ <- 1..@tens} class="block-ten"></i></div>
        <strong>{@tens * 10}</strong>
      </div>
      <div class="block-group">
        <div class="block-row">
          <span class="block-ones block-many"><i :for={_ <- 1..@ones} class="block-one"></i></span>
        </div>
        <strong>{@ones}</strong>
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

  def picture(%{picture: {:named_coins, _values}} = assigns) do
    ~H"""
    <div class="coins" aria-hidden="true">
      <span :for={value <- elem(@picture, 1)} class={"coin coin-named coin-#{value}"}>
        {coin_name(value)}
      </span>
    </div>
    """
  end

  def picture(%{picture: {:order, numbers, answer}} = assigns) do
    gap = 264 / (length(numbers) - 1)
    places = Enum.with_index(numbers, fn n, index -> {28 + index * gap, n, n == answer} end)

    assigns =
      assign(assigns,
        places: places,
        labels: for({x, n, _} <- places, do: {x, 106, n, true}),
        ticks: Enum.map(places, &elem(&1, 0))
      )

    ~H"""
    <svg class="picture" viewBox="0 64 320 48" aria-hidden="true">
      <.axis ticks={@ticks} labels={@labels} />
      <circle
        :for={{x, _, answer?} <- @places}
        cx={x}
        cy="80"
        r={if answer?, do: 9, else: 6}
        class={if answer?, do: "pic-end", else: "pic-start"}
      />
    </svg>
    """
  end

  def picture(%{picture: {:pencils, rows, answer}} = assigns) do
    assigns = assign(assigns, rows: Enum.with_index(rows), answer: answer)

    ~H"""
    <svg class="picture" viewBox="0 0 320 126" aria-hidden="true">
      <g :for={{{name, length}, index} <- @rows}>
        <text x="14" y={index * 42 + 27} class="pic-label pic-bold">{name}</text>
        <.pencil x={32} y={index * 42 + 10} length={length * 30} marked={name == @answer} />
      </g>
    </svg>
    """
  end

  def picture(%{picture: {:ruler, length, unit, answer}} = assigns) do
    assigns = assign(assigns, length: length, unit: unit, answer: answer)

    ~H"""
    <svg class="picture" viewBox="0 0 320 96" aria-hidden="true">
      <.pencil x={15} y={8} length={@length * 29} marked={false} />
      <line
        :if={@answer}
        x1={15 + @length * 29}
        y1="4"
        x2={15 + @length * 29}
        y2="44"
        class="pic-end-line"
      />
      <rect x="4" y="42" width="312" height="50" rx="4" class="pic-ruler" />
      <g :for={n <- 0..10}>
        <line x1={15 + n * 29} y1="42" x2={15 + n * 29} y2="54" class="pic-axis" />
        <text x={15 + n * 29} y="71" class={["pic-label", n == @answer && "pic-bold"]}>{n}</text>
      </g>
      <text x="160" y="87" class="pic-label">{@unit}</text>
    </svg>
    """
  end

  def picture(%{picture: {:parts, "circle", parts, shaded}} = assigns) do
    assigns =
      assign(assigns,
        slices: for(n <- 0..(parts - 1), do: {slice(n * 360 / parts, 360 / parts), n < shaded})
      )

    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 160 120" aria-hidden="true">
      <path :for={{d, shaded?} <- @slices} d={d} class={["pic-part", shaded? && "pic-shaded"]} />
    </svg>
    """
  end

  def picture(%{picture: {:parts, "rectangle", parts, shaded}} = assigns) do
    assigns =
      assign(assigns, width: 144 / parts, cells: for(n <- 0..(parts - 1), do: {n, n < shaded}))

    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 160 96" aria-hidden="true">
      <rect
        :for={{n, shaded?} <- @cells}
        x={8 + n * @width}
        y="12"
        width={@width}
        height="72"
        class={["pic-part", shaded? && "pic-shaded"]}
      />
    </svg>
    """
  end

  # Straight cuts are never equal in a circle, except down the middle.
  def picture(%{picture: {:uneven_strips, shape, parts}} = assigns) do
    cuts =
      case {shape, parts} do
        {_, 2} -> [0.3]
        {"circle", _} -> for n <- 1..(parts - 1), do: n / parts
        {"rectangle", 3} -> [0.2, 0.45]
        {"rectangle", 4} -> [0.12, 0.45, 0.7]
      end

    assigns = assign(assigns, shape: shape, cuts: cuts)

    ~H"""
    <svg
      class="picture picture-shape"
      viewBox={if @shape == "circle", do: "0 0 160 120", else: "0 0 160 96"}
      aria-hidden="true"
    >
      <%= if @shape == "circle" do %>
        <circle cx="80" cy="60" r="52" class="pic-part" />
        <line
          :for={cut <- @cuts}
          x1={28 + cut * 104}
          y1={60 - half_chord(cut)}
          x2={28 + cut * 104}
          y2={60 + half_chord(cut)}
          class="pic-part"
        />
      <% else %>
        <rect x="8" y="12" width="144" height="72" class="pic-part" />
        <line
          :for={cut <- @cuts}
          x1={8 + cut * 144}
          y1="12"
          x2={8 + cut * 144}
          y2="84"
          class="pic-part"
        />
      <% end %>
    </svg>
    """
  end

  def picture(%{picture: {:uneven_slices, parts}} = assigns) do
    sizes = %{2 => [110, 250], 3 => [70, 110, 180], 4 => [40, 130, 70, 120]}[parts]
    starts = Enum.scan([0 | sizes], &+/2)

    assigns =
      assign(assigns, slices: starts |> Enum.zip(sizes) |> Enum.map(fn {a, b} -> slice(a, b) end))

    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 160 120" aria-hidden="true">
      <path :for={d <- @slices} d={d} class="pic-part" />
    </svg>
    """
  end

  # The pieces and the shape they make are drawn to the same scale.
  def picture(%{picture: {:pieces, name}} = assigns) do
    piece = piece(name)
    width = piece |> Enum.map(&elem(&1, 0)) |> Enum.max()

    assigns =
      assign(assigns,
        shapes: [piece, Enum.map(piece, fn {x, y} -> {x + width + 0.5, y} end)],
        width: width * 2 + 0.5
      )

    ~H"""
    <.to_scale width={@width} shapes={@shapes} />
    """
  end

  def picture(%{picture: {:made, shape, pieces}} = assigns) do
    {outline, width} =
      case shape do
        "rectangle" -> {[{0, 0}, {4, 0}, {4, 2}, {0, 2}], 4}
        "square" -> {[{0, 0}, {2, 0}, {2, 2}, {0, 2}], 2}
        "triangle" -> {[{0, 2}, {2, 0}, {4, 2}], 4}
      end

    join =
      case {shape, pieces} do
        {_, nil} -> nil
        {"rectangle", "2 long triangles"} -> {0, 0, 4, 2}
        {"square", _} -> {0, 0, 2, 2}
        _ -> {2, 0, 2, 2}
      end

    assigns = assign(assigns, shapes: [outline], width: width, join: join)

    ~H"""
    <.to_scale width={@width} shapes={@shapes} join={@join} />
    """
  end

  def picture(%{picture: {:tally, rows}} = assigns) do
    assigns = assign(assigns, rows: rows)

    ~H"""
    <div class="chart" aria-hidden="true">
      <div :for={{name, count} <- @rows} class="chart-row">
        <strong>{String.capitalize(name)}</strong>
        <span class="chart-marks">
          <svg :for={size <- bundles(count)} class="tally" viewBox="0 0 44 34">
            <line :for={n <- 1..min(size, 4)} x1={n * 8} y1="4" x2={n * 8} y2="30" />
            <line :if={size == 5} x1="2" y1="27" x2="38" y2="7" />
          </svg>
        </span>
      </div>
    </div>
    """
  end

  def picture(%{picture: {:bar_graph, rows}} = assigns) do
    assigns = assign(assigns, rows: Enum.with_index(rows), bottom: length(rows) * 30 + 6)

    ~H"""
    <svg class="picture" viewBox={"0 0 320 #{@bottom + 20}"} aria-hidden="true">
      <g :for={n <- 0..10}>
        <line x1={86 + n * 22} y1="2" x2={86 + n * 22} y2={@bottom} class="pic-grid" />
        <text x={86 + n * 22} y={@bottom + 15} class="pic-label">{n}</text>
      </g>
      <g :for={{{name, count}, index} <- @rows}>
        <text x="80" y={index * 30 + 24} class="pic-label pic-row">{String.capitalize(name)}</text>
        <rect x="86" y={index * 30 + 8} width={count * 22} height="22" class="pic-bar" />
      </g>
    </svg>
    """
  end

  def picture(%{picture: {:objects, emoji, count, numbered}} = assigns) do
    assigns = assign(assigns, emoji: emoji, count: count, numbered: numbered)

    ~H"""
    <div class="objects" aria-hidden="true">
      <span :for={n <- 1..@count}>{@emoji}<small :if={@numbered}>{n}</small></span>
    </div>
    """
  end

  def picture(%{picture: {:line_up, emojis, marked}} = assigns) do
    assigns = assign(assigns, emojis: Enum.with_index(emojis), marked: marked)

    ~H"""
    <div class="line-up" aria-hidden="true">
      <span>🚩</span>
      <span :for={{emoji, index} <- @emojis} class={index == @marked && "line-up-marked"}>{emoji}</span>
    </div>
    """
  end

  def picture(%{picture: {:cubes, count, numbered}} = assigns) do
    assigns = assign(assigns, count: count, numbered: numbered)

    ~H"""
    <svg class="picture" viewBox="0 0 320 70" aria-hidden="true">
      <.pencil x={10} y={4} length={@count * 32} marked={false} />
      <g :for={n <- 0..(@count - 1)}>
        <rect x={10 + n * 32} y="34" width="32" height="32" class="pic-cube" />
        <text :if={@numbered} x={26 + n * 32} y="56" class="pic-label pic-bold">{n + 1}</text>
      </g>
    </svg>
    """
  end

  def picture(%{picture: {:perimeter, long, short}} = assigns) do
    assigns = assign(assigns, long: long, short: short)

    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 200 130" aria-hidden="true">
      <rect x="32" y="24" width="136" height="80" class="pic-shape" />
      <text x="100" y="18" class="pic-label pic-bold">{@long}</text>
      <text x="100" y="124" class="pic-label pic-bold">{@long}</text>
      <text x="18" y="70" class="pic-label pic-bold">{@short}</text>
      <text x="182" y="70" class="pic-label pic-bold">{@short}</text>
    </svg>
    """
  end

  def picture(%{picture: {:groups, emoji, groups, size}} = assigns) do
    assigns = assign(assigns, emoji: emoji, groups: groups, size: size)

    ~H"""
    <div class="groups" aria-hidden="true">
      <div :for={_ <- 1..@groups}>{String.duplicate(@emoji, @size)}</div>
    </div>
    """
  end

  def picture(%{picture: {:pairs, count}} = assigns) do
    assigns = assign(assigns, count: count)

    ~H"""
    <div class="pairs" aria-hidden="true">
      <span :for={n <- 1..@count} class={n == @count && rem(n, 2) == 1 && "pair-left-over"}></span>
    </div>
    """
  end

  def picture(%{picture: {:symmetry, shape}} = assigns) do
    lines =
      %{
        "square" => [{80, 4, 80, 116}, {24, 60, 136, 60}, {24, 4, 136, 116}, {136, 4, 24, 116}],
        "rectangle" => [{80, 16, 80, 108}, {2, 62, 158, 62}]
      }[shape]

    assigns = assign(assigns, lines: lines, corners: corners(shape))

    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 160 120" aria-hidden="true">
      <polygon points={Enum.map_join(@corners, " ", fn {x, y} -> "#{x},#{y}" end)} class="pic-shape" />
      <line :for={{x1, y1, x2, y2} <- @lines} x1={x1} y1={y1} x2={x2} y2={y2} class="pic-end-line" />
    </svg>
    """
  end

  def picture(%{picture: {:pictograph, emoji, rows}} = assigns) do
    assigns = assign(assigns, emoji: emoji, rows: rows)

    ~H"""
    <div class="chart" aria-hidden="true">
      <div :for={{name, count} <- @rows} class="chart-row">
        <strong>{String.capitalize(name)}</strong>
        <span class="chart-marks"><span :for={_ <- 1..count}>{@emoji}</span></span>
      </div>
      <div class="chart-key">Each {@emoji} is 1 child</div>
    </div>
    """
  end

  def picture(%{picture: {kind, "circle"}} = assigns) when kind in [:shape, :plain_shape] do
    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 160 120" aria-hidden="true">
      <circle cx="80" cy="60" r="48" class="pic-shape" />
    </svg>
    """
  end

  def picture(%{picture: {kind, "semicircle"}} = assigns) when kind in [:shape, :plain_shape] do
    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 160 96" aria-hidden="true">
      <path d="M 14 82 A 66 66 0 0 1 146 82 Z" class="pic-shape" />
    </svg>
    """
  end

  def picture(%{picture: {kind, name}} = assigns) when kind in [:shape, :plain_shape] do
    assigns =
      assign(assigns,
        corners: corners(name),
        dots: if(kind == :shape, do: corners(name), else: [])
      )

    ~H"""
    <svg class="picture picture-shape" viewBox="0 0 160 120" aria-hidden="true">
      <polygon points={Enum.map_join(@corners, " ", fn {x, y} -> "#{x},#{y}" end)} class="pic-shape" />
      <circle :for={{x, y} <- @dots} cx={x} cy={y} r="7" class="pic-end" />
    </svg>
    """
  end

  def picture(%{picture: {:emoji, _text}} = assigns) do
    ~H"""
    <div class="picture-emoji" aria-hidden="true">{elem(@picture, 1)}</div>
    """
  end

  def picture(assigns), do: ~H""

  attr :x, :any, required: true
  attr :y, :any, required: true
  attr :length, :any, required: true
  attr :marked, :boolean, required: true

  # `length` is the whole pencil, up to its tip
  defp pencil(assigns) do
    ~H"""
    <g class={["pic-pencil", @marked && "pic-marked"]}>
      <rect x={@x} y={@y} width={@length - 16} height="24" />
      <polygon points={"#{@x + @length - 16},#{@y} #{@x + @length},#{@y + 12} #{@x + @length - 16},#{@y + 24}"} />
    </g>
    """
  end

  attr :width, :any, required: true
  attr :shapes, :list, required: true
  attr :join, :any, default: nil

  defp to_scale(assigns) do
    ~H"""
    <svg
      class="to-scale"
      style={"--units: #{@width + 0.2}"}
      viewBox={"-0.1 -0.1 #{@width + 0.2} 2.2"}
      aria-hidden="true"
    >
      <polygon
        :for={shape <- @shapes}
        points={Enum.map_join(shape, " ", fn {x, y} -> "#{x},#{y}" end)}
      />
      <line
        :if={@join}
        x1={elem(@join, 0)}
        y1={elem(@join, 1)}
        x2={elem(@join, 2)}
        y2={elem(@join, 3)}
      />
    </svg>
    """
  end

  defp piece("2 small triangles"), do: [{0, 0}, {0, 2}, {2, 2}]
  defp piece("2 long triangles"), do: [{0, 0}, {0, 2}, {4, 2}]
  defp piece("2 pointy triangles"), do: [{0, 2}, {1, 0}, {2, 2}]
  defp piece("2 squares"), do: [{0, 0}, {2, 0}, {2, 2}, {0, 2}]
  defp piece("2 wide rectangles"), do: [{0, 0}, {3, 0}, {3, 2}, {0, 2}]

  # Half the height of a circle at a cut, from 0 at the left to 1 at the right
  defp half_chord(cut), do: Float.round(52 * :math.sqrt(1 - (2 * cut - 1) ** 2), 2)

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

  defp coin_name(1), do: "penny"
  defp coin_name(5), do: "nickel"
  defp coin_name(10), do: "dime"
  defp coin_name(25), do: "quarter"

  # Tally marks come in bundles of five: 7 is [5, 2]
  defp bundles(count) when count > 5, do: [5 | bundles(count - 5)]
  defp bundles(count), do: [count]

  # Corners of a shape with equal sides, turned by some degrees
  defp regular(sides, turn) do
    for n <- 0..(sides - 1) do
      radians = (n * 360 / sides + turn) * :math.pi() / 180
      {Float.round(80 + 52 * :math.sin(radians), 1), Float.round(62 - 52 * :math.cos(radians), 1)}
    end
  end

  # A slice of a circle, in degrees clockwise from the top
  defp slice(start, size) do
    [{x1, y1}, {x2, y2}] =
      for angle <- [start, start + size] do
        radians = angle * :math.pi() / 180

        {Float.round(80 + 52 * :math.sin(radians), 2),
         Float.round(60 - 52 * :math.cos(radians), 2)}
      end

    "M 80 60 L #{x1} #{y1} A 52 52 0 #{if size > 180, do: 1, else: 0} 1 #{x2} #{y2} Z"
  end

  defp corners("pentagon"), do: regular(5, 0)
  defp corners("octagon"), do: regular(8, 22.5)
  defp corners("hexagon"), do: [{52, 12}, {108, 12}, {136, 60}, {108, 108}, {52, 108}, {24, 60}]
  defp corners("trapezoid"), do: [{50, 20}, {110, 20}, {146, 100}, {14, 100}]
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
