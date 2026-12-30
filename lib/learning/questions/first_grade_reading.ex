defmodule Learning.Questions.FirstGradeReading do
  @moduledoc """
  First grade reading questions, for the reading check and its practice.

  The skills follow Star Early Literacy, which most Florida first graders take in
  fall and winter. The questions follow Florida's first grade standards.

  Star's formats are copied, but its questions aren't. Words that a child should
  be able to read alone, such as a story, are never read aloud.
  """

  @main_skills ~w(sounds phonics vocabulary sentences stories facts)
  @other_skills ~w(word_parts)

  # {word, a word that rhymes, words that don't}
  @rhymes [
    {"cat", "hat", ~w(cup dog can)},
    {"sun", "run", ~w(sit moon sand)},
    {"cake", "lake", ~w(cook milk king)},
    {"tree", "bee", ~w(leaf top toy)},
    {"ball", "tall", ~w(bat bell game)},
    {"night", "light", ~w(nest day neck)}
  ]

  # {word, a word that starts the same, words that don't}
  @same_start [
    {"sock", "sun", ~w(zoo fan moon)},
    {"ship", "shoe", ~w(sip chair top)},
    {"bird", "bus", ~w(dog pig van)},
    {"chair", "cheese", ~w(ship key cat)}
  ]

  @same_end [
    {"dog", "bag", ~w(dot door cup)},
    {"bus", "grass", ~w(bug bat sun)},
    {"fish", "brush", ~w(fan miss lunch)},
    {"rain", "moon", ~w(ram rake lake)}
  ]

  @same_middle [
    {"cat", "map", ~w(cup kit hot)},
    {"pig", "sit", ~w(pan bug pot)},
    {"bed", "ten", ~w(bad bus lid)},
    {"bug", "cup", ~w(bag big dog)}
  ]

  # {word, what's left without its first sound, wrong answers}
  @first_sound_off [
    {"smile", "mile", ~w(smell mill while)},
    {"train", "rain", ~w(tan ran trap)},
    {"clock", "lock", ~w(rock click look)},
    {"stop", "top", ~w(step mop tap)},
    {"snail", "nail", ~w(sail nap snow)},
    {"flip", "lip", ~w(flap lap sip)}
  ]

  @sound_counts [{"ship", 3}, {"bee", 2}, {"frog", 4}, {"lamp", 4}, {"shoe", 2}, {"fish", 3}]

  # {picture, word, words that look or sound similar}
  @picture_words %{
    1 => [
      {"🐱", "cat", ~w(cot cut cap)},
      {"🐶", "dog", ~w(dig dot log)},
      {"🐷", "pig", ~w(peg big pin)},
      {"🐛", "bug", ~w(bag big hug)},
      {"🛏️", "bed", ~w(bad bid red)},
      {"🦇", "bat", ~w(bit but bad)},
      {"📦", "box", ~w(fox bog bit)},
      {"🚌", "bus", ~w(but bun us)}
    ],
    2 => [
      {"🚢", "ship", ~w(chip shop sip)},
      {"🐟", "fish", ~w(fist dish fin)},
      {"🦆", "duck", ~w(dock luck dust)},
      {"🥁", "drum", ~w(drip dug plum)},
      {"🐸", "frog", ~w(fog from flag)},
      {"⭐", "star", ~w(stir scar stop)},
      {"🪑", "chair", ~w(chain hair chat)},
      {"🌳", "tree", ~w(three try free)},
      {"👑", "crown", ~w(clown brown crow)}
    ],
    3 => [
      {"🎂", "cake", ~w(bake cape cap)},
      {"🌧️", "rain", ~w(ran run train)},
      {"🐦", "bird", ~w(bread barn burn)},
      {"🌽", "corn", ~w(cone coin barn)},
      {"🍃", "leaf", ~w(left loaf life)},
      {"🪁", "kite", ~w(kit cute bite)},
      {"🥄", "spoon", ~w(spin soon spot)},
      {"🏠", "house", ~w(horse mouse hose)},
      {"🐴", "horse", ~w(house hose nurse)}
    ]
  }

  @compounds ~w(cupcake sunshine rainbow football snowman bedroom backpack pancake)
  @not_compounds ~w(banana pencil tiger happy garden yellow monkey water kitten rabbit)

  @syllables [
    {"dog", 1},
    {"fish", 1},
    {"tiger", 2},
    {"rabbit", 2},
    {"pencil", 2},
    {"banana", 3},
    {"elephant", 3},
    {"dinosaur", 3},
    {"watermelon", 4},
    {"alligator", 4}
  ]

  # {question, answer, wrong answers, explanation}
  @endings [
    {"Which word means it already happened?", "jumped", ~w(jumping jump jumps),
     "The ending \"ed\" means it already happened."},
    {"Which word fits? One fox, two ...", "foxes", ~w(fox foxed foxing),
     "Add \"es\" to \"fox\" for more than one."},
    {"Which word fits? One cup, three ...", "cups", ~w(cup cupped cupping),
     "Add \"s\" to \"cup\" for more than one."},
    {"Which word means the most tall?", "tallest", ~w(tall taller tallness),
     "The ending \"est\" means the most."},
    {"Which word means not happy?", "unhappy", ~w(happier happily happiest),
     "The beginning \"un\" means not."},
    {"Which word means to read again?", "reread", ~w(reader reading reads),
     "The beginning \"re\" means again."},
    {"Which word means more fast?", "faster", ~w(fast fastest fasts),
     "The ending \"er\" means more."}
  ]

  @vocabulary %{
    1 => [
      {"Which one is an animal?", "horse", ~w(table apple shirt), "A horse is an animal."},
      {"Which one is a fruit?", "banana", ~w(chair bread shoe), "A banana is a fruit."},
      {"Which one do you wear?", "coat", ~w(lamp spoon truck), "You wear a coat."},
      {"Which word is a color?", "green", ~w(round soft seven), "Green is a color."},
      {"Which word is the opposite of \"big\"?", "little", ~w(tall huge round),
       "Something little is not big."},
      {"Which word is the opposite of \"up\"?", "down", ~w(over top in),
       "Up and down are opposites."},
      {"Which word is the opposite of \"hot\"?", "cold", ~w(warm red dry),
       "Hot and cold are opposites."}
    ],
    2 => [
      {"Which word means the same as \"happy\"?", "glad", ~w(mad tired small),
       "Glad is another word for happy."},
      {"Which word means the same as \"fast\"?", "quick", ~w(slow loud soft),
       "Quick is another word for fast."},
      {"Which word means the same as \"begin\"?", "start", ~w(stop wait finish),
       "Start is another word for begin."},
      {"Which word means the same as \"yell\"?", "shout", ~w(whisper sleep smile),
       "Shout is another word for yell."},
      {"Which word is the opposite of \"empty\"?", "full", ~w(clean open small),
       "A full cup is not empty."},
      {"Which word is the opposite of \"near\"?", "far", ~w(close next here),
       "Something far is not near."},
      {"Which one does not belong with the others?", "truck", ~w(carrot corn peas),
       "The others are vegetables. A truck isn't."},
      {"Which one does not belong with the rest?", "pillow", ~w(hammer saw drill),
       "The others are tools. A pillow isn't."}
    ],
    3 => [
      {"Which sentence uses \"bat\" to mean an animal?", "The bat flew at night.",
       ["I hit the ball with a bat.", "The bat is made of wood.", "She swings the bat."],
       "Only an animal can fly at night."},
      {"Which sentence uses \"bark\" to mean part of a tree?", "The bark is rough and brown.",
       ["I heard the dog bark.", "Dogs bark at cats.", "His bark is very loud."],
       "A tree's bark is its rough outside."},
      {"Which sentence uses \"park\" to mean a place?", "We play at the park.",
       ["Mom will park the car.", "Park the bus over there.", "You can park here."],
       "You can play at a park. The others are about stopping a car."},
      {"Which word means \"very, very big\"?", "enormous", ~w(little gentle narrow),
       "Something enormous is very, very big."},
      {"Which word means \"very, very cold\"?", "freezing", ~w(warm boiling damp),
       "Freezing is even colder than cold."},
      {"Which word means \"very tired\"?", "exhausted", ~w(excited hungry curious),
       "If you're exhausted, you need a rest."},
      {"What does it mean to be \"gentle\" with a kitten?", "To touch it softly",
       ["To run after it", "To feed it a lot", "To shout at it"],
       "Gentle means soft and careful."}
    ]
  }

  # {sentence, answer, wrong answers, explanation}
  @sentences %{
    1 => [
      {"I ___ my teeth at night.", "brush", ~w(kick sing read), "You brush your teeth."},
      {"The ___ swims in the pond.", "fish", ~w(chair shoe tree), "A fish can swim."},
      {"We eat soup with a ___.", "spoon", ~w(sock book hat), "A spoon holds soup."},
      {"Birds can ___.", "fly", ~w(write drive read), "Birds have wings, so they can fly."},
      {"I put ___ on my feet.", "shoes", ~w(hats cups gloves), "Shoes go on your feet."},
      {"It is dark. Turn on the ___.", "light", ~w(door soup grass), "A light helps you see."},
      {"The cow lives on a ___.", "farm", ~w(cup boat star), "Cows live on farms."}
    ],
    2 => [
      {"The cat hid ___ the bed.", "under", ~w(because very until),
       "\"Under\" tells where the cat hid."},
      {"Yesterday I ___ to the beach.", "went", ~w(go going goes),
       "Yesterday is over, so the word is \"went\"."},
      {"Wear a coat ___ it is cold.", "because", ~w(but or under), "\"Because\" tells why."},
      {"I was thirsty, so I drank ___.", "water", ~w(bread sand socks),
       "You drink water when you're thirsty."},
      {"The box was too ___ to lift.", "heavy", ~w(happy empty quiet),
       "Heavy things are hard to lift."},
      {"Be ___. The baby is asleep.", "quiet", ~w(loud fast messy),
       "A loud noise would wake the baby."},
      {"There are three ___ in the tree.", "birds", ~w(bird water sky),
       "\"Three\" means more than one, so it's \"birds\"."}
    ],
    3 => [
      {"The ice cream ___ in the hot sun.", "melted", ~w(froze barked grew),
       "Heat makes ice cream melt."},
      {"Ana felt ___ when she won the race.", "proud", ~w(angry bored lost),
       "You feel proud when you do well."},
      {"The desert is dry because it ___ rains.", "rarely", ~w(always often loudly),
       "\"Rarely\" means almost never."},
      {"Tim ___ the door so the cat could come in.", "opened", ~w(locked painted closed),
       "The cat can only come in if the door is open."},
      {"First we mix the dough. ___ we bake it.", "Then", ~w(Before Because Never),
       "\"Then\" tells what comes next."},
      {"The ant carried a crumb that was ___ than its head.", "bigger", ~w(big biggest bigs),
       "Use \"bigger\" with \"than\"."},
      {"The glass can break, so carry it ___.", "carefully", ~w(quickly loudly never),
       "Being careful keeps the glass safe."}
    ]
  }

  @kite %{
    title: "The Red Kite",
    lines: [
      "Ben has a red kite.",
      "The wind takes it up high.",
      "The kite gets stuck in a tree.",
      "Dad gets it down with a rake."
    ]
  }
  @nap %{
    title: "Pip's Nap",
    lines: [
      "Pip is a little cat.",
      "She looks for a place to nap.",
      "The box is too small.",
      "The chair is too hard.",
      "Pip naps on Mom's lap."
    ]
  }
  @tooth %{
    title: "My Tooth",
    lines: [
      "I had a loose tooth.",
      "I bit a big apple.",
      "My tooth came out!",
      "I showed it to my teacher."
    ]
  }
  @ant %{
    title: "Ant's Crumb",
    lines: [
      "Ant found a big crumb.",
      "She could not lift it.",
      "Her friends came to help.",
      "They took it home together."
    ]
  }
  @rain %{
    title: "A Wet Day",
    lines: [
      "Mia wants to go to the park.",
      "But it rains and rains.",
      "Mia makes a tent with a sheet.",
      "She plays in it with her brother.",
      "\"This is more fun than the park!\" she says."
    ]
  }
  @race %{
    title: "The Race",
    lines: [
      "Rabbit and Turtle had a race.",
      "Rabbit ran fast, then stopped to nap.",
      "Turtle was slow, but he did not stop.",
      "Turtle won the race!"
    ]
  }
  @cookie %{
    title: "The Cookie",
    lines: [
      "Sam broke his sister's cookie.",
      "He wanted to hide it.",
      "Then he told her what he did.",
      "\"Thank you for telling me,\" she said.",
      "Sam gave her his cookie."
    ]
  }
  @gus %{
    title: "Gus",
    lines: [
      "Gus is my dog.",
      "He digs in the mud.",
      "I wash him in the tub.",
      "Gus shakes, and I get wet too!"
    ]
  }

  @bees %{
    title: "Bees",
    lines: ["Busy bee,", "Buzz by me.", "", "Find a flower,", "Stay an hour."]
  }
  @bedtime %{
    title: "Bedtime",
    lines: [
      "The sun goes down,",
      "The sky turns red.",
      "",
      "The stars come out,",
      "I go to bed.",
      "",
      "Good night, moon,",
      "I'll see you soon."
    ]
  }
  @frog_song %{
    title: "Hop, Frog",
    lines: ["Hop, frog, hop,", "Do not stop.", "Jump in the pool,", "Where it is cool."]
  }

  # {text, question, answer, wrong answers, lines that show it, explanation or nil}
  @stories %{
    1 => [
      {@kite, "Who has a kite?", "Ben", ["Dad", "Mom", "A bird"], [0], nil},
      {@kite, "Which word tells how the kite looks?", "red", ["stuck", "tree"], [0],
       "Red is a color, so it tells how the kite looks."},
      {@nap, "What is Pip?", {"A cat", "🐱"}, [{"A dog", "🐶"}, {"A bird", "🐦"}, {"A fish", "🐟"}],
       [0], nil},
      {@tooth, "What did the child bite?", {"An apple", "🍎"},
       [{"A carrot", "🥕"}, {"A cookie", "🍪"}, {"Corn", "🌽"}], [1], nil},
      {@ant, "What did Ant find?", "A crumb", ["A leaf", "A friend", "A home"], [0], nil},
      {@rain, "What does Mia make?", "A tent", ["A kite", "A cake", "A boat"], [2], nil},
      {@gus, "Where does Gus dig?", "In the mud", ["In the tub", "In the snow", "In the house"],
       [1], nil}
    ],
    2 => [
      {@kite, "What is the problem in the story?", "The kite is stuck",
       ["Ben is lost", "The rake is broken", "It is raining"], [2], nil},
      {@kite, "What happens at the end of the story?", "Dad gets the kite down",
       ["The kite gets stuck", "The wind blows", "Ben buys a new kite"], [3], nil},
      {@nap, "Why doesn't Pip nap in the box?", "It is too small",
       ["It is too hard", "It is too wet", "Mom is in it"], [2], nil},
      {@nap, "Where does Pip nap at the end?", "On Mom's lap",
       ["In the box", "On the chair", "On the bed"], [4], nil},
      {@tooth, "What made the tooth come out?", "Biting an apple",
       ["Brushing it", "Talking to the teacher", "Eating candy"], [1, 2], nil},
      {@rain, "Why doesn't Mia go to the park?", "It is raining",
       ["It is dark", "She is sick", "The park is closed"], [1], nil},
      {@race, "Why did Rabbit lose the race?", "He stopped to nap",
       ["He was too slow", "He got lost", "He hurt his foot"], [1], nil},
      {@gus, "What happens right after Gus gets a bath?", "He shakes",
       ["He digs in the mud", "He goes to sleep", "He eats"], [3], nil},
      {@bees, "How many stanzas does this poem have?", "2", ["1", "3", "4"], [],
       "A stanza is a group of lines. A space comes between them. Count the groups: 2."},
      {@bedtime, "How many stanzas does this poem have?", "3", ["2", "6", "8"], [],
       "A stanza is a group of lines. A space comes between them. Count the groups: 3."},
      {@frog_song, "How many stanzas does this poem have?", "1", ["2", "3", "4"], [],
       "A stanza is a group of lines. There are no spaces here, so it's all 1 group."}
    ],
    3 => [
      {@tooth, "Who is telling the story?", "The child who lost a tooth",
       ["The teacher", "The apple", "The child's mom"], [0, 2],
       "The story says \"my tooth\", so the child is telling it."},
      {@gus, "Who is telling this story?", "The person who owns Gus",
       ["Gus", "A teacher", "Another dog"], [0],
       "The story says \"my dog\", so Gus's owner is telling it."},
      {@ant, "What lesson does this story teach?", "Working together helps",
       ["Eat your dinner", "Do not talk to friends", "Always be first"], [1, 2, 3],
       "Ant couldn't lift it alone, but she could with her friends."},
      {@race, "What lesson can you learn from Turtle?", "Keep trying and don't stop",
       ["Take a nap", "Run fast", "Don't race"], [2, 3],
       "Turtle was slow, but he won because he kept going."},
      {@cookie, "What lesson does Sam learn?", "It is good to tell the truth",
       ["Cookies are bad", "Hide what you break", "Never share"], [2, 3],
       "Sam told the truth, and his sister thanked him."},
      {@rain, "How does Mia feel at the end?", "Happy", ["Sad", "Scared", "Sleepy"], [4],
       "She says the tent is more fun than the park, so she's happy."},
      {@bedtime, "Which word rhymes with \"red\" in the poem?", "bed", ["down", "moon", "stars"],
       [1, 4], "\"Red\" and \"bed\" end with the same sound."},
      {@frog_song, "Which word rhymes with \"pool\" in the poem?", "cool",
       ["hop", "stop", "jump"], [2, 3], "\"Pool\" and \"cool\" end with the same sound."}
    ]
  }

  @ducks %{
    title: "Ducks",
    lines: [
      "Ducks live near water.",
      "They eat plants and bugs.",
      "Baby ducks are called ducklings.",
      "Ducks can swim and fly."
    ]
  }
  @apples %{
    title: "Apples",
    lines: [
      "Apples grow on trees.",
      "They have seeds inside.",
      "People pick apples in the fall.",
      "You can bake them in a pie."
    ]
  }
  @bikes %{
    title: "Bikes",
    lines: [
      "Bikes take you to fun places.",
      "Riding a bike makes you strong.",
      "Bikes do not make the air dirty.",
      "You can ride with your friends."
    ]
  }
  @library %{
    title: "The Library",
    lines: [
      "A library has a lot of books.",
      "You can take books home.",
      "Then you bring them back.",
      "The library is the best place in town!"
    ]
  }
  @penguins %{
    title: "Penguins",
    lines: [
      "Penguins are birds, but they can't fly.",
      "They use their wings to swim.",
      "They eat fish.",
      "Many penguins live where it is cold."
    ]
  }
  @cactus %{
    title: "Cactus Plants",
    lines: [
      "A cactus grows in the desert.",
      "It does not need much rain.",
      "It keeps water inside.",
      "Birds make homes in it."
    ]
  }
  @contents %{
    title: "All About Bees: Contents",
    lines: [
      "What Bees Eat ... 4",
      "Where Bees Live ... 8",
      "Making Honey ... 12",
      "Glossary ... 15"
    ]
  }

  # Lists of facts, where the answers are the sentences themselves
  @fact_lists [
    {"Fox Facts", "Which sentence tells how foxes look?", "Foxes have red fur.",
     ["Foxes hunt at night.", "Foxes can run fast.", "Foxes live in dens."],
     "Red fur is something you can see."},
    {"Rabbit Facts", "Which sentence tells what rabbits eat?", "Rabbits like grass and carrots.",
     ["Rabbits have long ears.", "Rabbits hop.", "Rabbits live in holes."],
     "Grass and carrots are food."},
    {"Whale Facts", "Which sentence tells where whales live?", "Whales swim in the sea.",
     ["Whales are very big.", "Whales eat small fish.", "Whales sing songs."],
     "The sea is a place."}
  ]

  @facts %{
    1 => [
      {@ducks, "What are baby ducks called?", "Ducklings", ["Puppies", "Chicks", "Kittens"], [2],
       nil},
      {@apples, "Where do apples grow?", "On trees",
       ["In the sea", "Under the ground", "In a pie"], [0], nil},
      {@penguins, "What do penguins eat?", {"Fish", "🐟"},
       [{"Apples", "🍎"}, {"Grass", "🌿"}, {"Bread", "🍞"}], [2], nil},
      {@library, "What can you take home from a library?", {"Books", "📚"},
       [{"Food", "🍕"}, {"Pets", "🐶"}, {"Toys", "🧸"}], [1], nil}
    ],
    2 => [
      {@ducks, "What is this text mostly about?", "Ducks", ["Water", "Bugs", "Plants"],
       [0, 1, 2, 3], "Every sentence tells about ducks."},
      {@penguins, "What is this mostly about?", "Penguins", ["Fish", "Cold places", "Flying"],
       [0, 1, 2, 3], "Every sentence tells about penguins."},
      {@apples, "When do people pick apples?", "In the fall",
       ["In the spring", "At night", "In the winter"], [2], nil},
      {@penguins, "How do penguins use their wings?", "To swim", ["To fly", "To eat", "To walk"],
       [1], nil},
      {@cactus, "Why can a cactus live with little rain?", "It keeps water inside",
       ["Birds bring it water", "It lives near the sea", "It has no roots"], [2], nil},
      {@contents, "Which page tells about bee homes?", "8", ["4", "12", "15"], [1], nil},
      {@contents, "Which page tells what bees eat?", "4", ["8", "12", "15"], [0], nil}
    ],
    3 => [
      {@bikes, "What does the author think about bikes?", "Bikes are good for you",
       ["Bikes are too slow", "Bikes cost too much", "Bikes are hard to ride"], [0, 1, 2],
       "The author tells only good things about bikes."},
      {@library, "Which sentence tells what the author thinks, not a fact?",
       "The library is the best place in town!",
       ["A library has a lot of books.", "You can take books home.", "Then you bring them back."],
       [3], "\"Best\" tells what someone thinks. Other people might not agree."},
      {@contents, "Where can you look up what a bee word means?", "Glossary",
       ["What Bees Eat", "Where Bees Live", "Making Honey"], [3],
       "A glossary is a list of words and what they mean."},
      {Map.put(@ducks, :labels, {"🦆", ["orange bill", "soft feathers", "webbed feet"]}),
       "What does the picture tell you that the words don't?", "Ducks have webbed feet",
       ["Ducks can swim", "Ducks eat bugs", "Ducks live near water"], [],
       "Webbed feet are in the picture's labels, but not in the sentences."},
      {Map.put(@cactus, :labels, {"🌵", ["sharp spines", "thick stem"]}),
       "What do you learn from the picture, but not the words?", "A cactus has sharp spines",
       ["A cactus grows in the desert", "Birds live in a cactus", "A cactus keeps water inside"],
       [], "Sharp spines are in the picture's labels, but not in the sentences."}
    ]
  }

  # {two texts, details only in the first, in both, and only in the second}
  @compare [
    {[
       %{title: "Frogs", lines: ["Frogs lay eggs.", "They can hop.", "They can swim."]},
       %{title: "Fish", lines: ["Fish lay eggs.", "They have scales.", "They can swim."]}
     ], ["hop"], ["lay eggs", "swim"], ["have scales"]},
    {[
       %{
         title: "Cars",
         lines: ["Cars have motors.", "They have four wheels.", "They take you places."]
       },
       %{
         title: "Bikes",
         lines: ["Bikes have pedals.", "They have two wheels.", "They take you places."]
       }
     ], ["have motors", "have four wheels"], ["take you places"], ["have pedals"]},
    {[
       %{title: "Dogs", lines: ["Dogs have fur.", "They bark.", "They like to go on walks."]},
       %{title: "Cats", lines: ["Cats have fur.", "They purr.", "They can climb trees."]}
     ], ["bark"], ["have fur"], ["purr", "climb trees"]}
  ]

  def skills("first"), do: @main_skills ++ @other_skills

  @doc "The skill for each of 27 questions, as many as on Star Early Literacy."
  def check_plan("first") do
    round = skills("first")
    round ++ round ++ round ++ @main_skills
  end

  @doc "A question that isn't in `seen`, unless there are none left."
  def new_question(skill, "first", level, seen) do
    questions = skill |> bank(level) |> Enum.shuffle()
    question = Enum.find(questions, hd(questions), &({&1.question, &1.answer} not in seen))
    Map.merge(question, %{type: skill, level: level, options: Enum.shuffle(question.options)})
  end

  @doc "Every question for a skill at a level."
  def bank("sounds", 1) do
    for({word, answer, wrong} <- @rhymes, do: rhyme(word, answer, wrong)) ++
      for {word, answer, wrong} <- @same_start do
        "Which word starts with the same sound as \"#{word}\"?"
        |> spoken(answer, wrong, "Say each word slowly. Listen to how it starts.")
        |> explain("\"#{word}\" and \"#{answer}\" start with the same sound.")
      end
  end

  def bank("sounds", 2) do
    for {place, words, verb} <- [{"ends", @same_end, "end"}, {"middle", @same_middle, nil}],
        {word, answer, wrong} <- words do
      if verb do
        "Which word #{place} with the same sound as \"#{word}\"?"
        |> spoken(answer, wrong, "Say each word slowly. Listen to how it ends.")
        |> explain("\"#{word}\" and \"#{answer}\" #{verb} with the same sound.")
      else
        "Which word has the same middle sound as \"#{word}\"?"
        |> spoken(answer, wrong, "Say each word slowly. Listen to the middle.")
        |> explain("\"#{word}\" and \"#{answer}\" have the same sound in the middle.")
      end
    end
  end

  def bank("sounds", 3) do
    for({word, answer, wrong} <- @first_sound_off) do
      "Say \"#{word}\". Now take off its first sound. What word is left?"
      |> spoken(answer, wrong, "Say the word slowly. Then say it again without the start.")
      |> explain("Take the first sound off \"#{word}\" and you get \"#{answer}\".")
    end ++
      for {word, count} <- @sound_counts do
        "How many sounds do you hear in \"#{word}\"?"
        |> counting(count, "Say it slowly. Put up a finger for each sound, not each letter.")
        |> explain(
          "Say \"#{word}\" slowly. It has #{count} sounds. Two letters can make 1 sound."
        )
      end
  end

  def bank("phonics", level) do
    for {emoji, word, wrong} <- @picture_words[level] do
      "Which word goes with the picture?"
      |> question(word, wrong, "Say what the picture shows. Then sound out each word.")
      |> Map.put(:picture, {:emoji, emoji})
      |> explain(
        "This picture shows a word that's spelled #{spell(word)}. That says \"#{word}\"."
      )
    end
  end

  def bank("word_parts", 1) do
    for {word, index} <- Enum.with_index(@compounds) do
      wrong = for n <- 0..2, do: Enum.at(@not_compounds, rem(index + n * 3, 10))

      "Which word is made of two smaller words?"
      |> spoken(word, wrong, "Look for a word you know inside each one.")
      |> explain("\"#{word}\" is two words put together.")
    end
  end

  def bank("word_parts", 2) do
    for {word, count} <- @syllables do
      "How many syllables are in \"#{word}\"?"
      |> counting(count, "Clap for each part as you say the word.")
      |> explain("Say \"#{word}\" and clap for each part. That's #{count}.")
    end
  end

  def bank("word_parts", 3),
    do: from_list(@endings, "Look at how each word starts and ends.")

  def bank("vocabulary", level),
    do: from_list(@vocabulary[level], "Think about what each one means.")

  def bank("sentences", level) do
    for {sentence, answer, wrong, explanation} <- @sentences[level] do
      "Which word fits in the sentence?"
      |> question(answer, wrong, "Try each word in the sentence. Which one makes sense?")
      |> Map.put(:passages, [%{lines: [sentence]}])
      |> explain(explanation)
    end
  end

  def bank("stories", level), do: about_texts(@stories[level], "Read the story again.")

  def bank("facts", 1) do
    lists =
      for {title, text, answer, wrong, explanation} <- @fact_lists do
        text
        |> question(answer, wrong, "Read each sentence. What does it tell you?")
        |> Map.put(:passages, [%{title: title, lines: []}])
        |> explain(explanation)
      end

    lists ++ about_texts(@facts[1], "Read the text again.")
  end

  def bank("facts", 2), do: about_texts(@facts[2], "Read the text again.")

  def bank("facts", 3) do
    about_texts(@facts[3], "Read the text again.") ++
      for {[a, b] = texts, first, both, second} <- @compare,
          do: compare(texts, a, b, first, both, second)
  end

  defp rhyme(word, answer, wrong) do
    "Which word rhymes with \"#{word}\"?"
    |> spoken(answer, wrong, "Rhyming words end with the same sounds.")
    |> explain("\"#{word}\" and \"#{answer}\" end with the same sounds.")
  end

  defp from_list(list, hint) do
    for {text, answer, wrong, explanation} <- list,
        do: text |> spoken(answer, wrong, hint) |> explain(explanation)
  end

  defp about_texts(list, hint) do
    for {text, question, answer, wrong, lines, explanation} <- list do
      shown = Enum.map(lines, &Enum.at(text.lines, &1))

      question
      |> with_pictures(answer, wrong, hint)
      |> Map.put(:passages, [text])
      |> Map.put(:evidence, lines)
      |> explain(explanation || "The text says, “#{Enum.join(shown, " ")}”")
    end
  end

  defp with_pictures(text, {answer, _} = right, wrong, hint) do
    all = [right | wrong]

    text
    |> question(answer, Enum.map(wrong, &elem(&1, 0)), hint)
    |> Map.put(:option_pictures, Map.new(all, fn {name, emoji} -> {name, {:emoji, emoji}} end))
  end

  defp with_pictures(text, answer, wrong, hint), do: spoken(text, answer, wrong, hint)

  defp compare(texts, a, b, first, both, second) do
    bins = ["Only #{String.downcase(a.title)}", "Both", "Only #{String.downcase(b.title)}"]

    right =
      for {details, bin} <- Enum.zip([first, both, second], bins), detail <- details, into: %{} do
        {detail, bin}
      end

    %{
      question: "Where does each one go? #{a.title}, #{String.downcase(b.title)}, or both?",
      bins: bins,
      options: Map.keys(right),
      answer: Learning.Questions.sorted_answer(right),
      passages: texts,
      hint: "Look for each one in both texts.",
      mistakes: %{}
    }
    |> say([])
    |> explain(
      "Both texts say #{Enum.map_join(both, " and ", &"\"#{&1}\"")}. Only one text says each of the others."
    )
  end

  defp counting(text, count, hint) do
    wrong =
      [1, 2, 3, 4, 5] |> List.delete(count) |> Enum.sort_by(&abs(&1 - count)) |> Enum.take(3)

    question(text, to_string(count), Enum.map(wrong, &to_string/1), hint)
  end

  # The answers are read aloud too, because reading them isn't what's being tested.
  defp spoken(text, answer, wrong, hint) do
    question = question(text, answer, wrong, hint)
    say(question, question.options)
  end

  defp question(text, answer, wrong, hint) do
    say(
      %{question: text, answer: answer, options: [answer | wrong], hint: hint, mistakes: %{}},
      []
    )
  end

  defp say(question, options), do: Map.put(question, :read_options, options != [])

  defp explain(question, text), do: Map.put(question, :explain, %{text: text, picture: nil})

  defp spell(word), do: word |> String.graphemes() |> Enum.join("-")
end
