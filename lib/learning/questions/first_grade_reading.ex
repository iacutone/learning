defmodule Learning.Questions.FirstGradeReading do
  @moduledoc """
  First grade reading questions, for the reading check and its practice.

  The skills follow Star Early Literacy, which most Florida first graders take in
  fall and winter. The questions follow Florida's first grade standards.

  Star's formats are copied, but its questions aren't. Words that a child should
  be able to read alone, such as a story, aren't read aloud. Listening questions
  are the exception, because Star Early Literacy reads its stories aloud.
  """

  @skills ~w(sounds phonics vocabulary sentences stories listening facts word_parts)

  # These get four questions in a check. The rest get three.
  @asked_most ~w(phonics stories listening)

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

  # {word to listen for, words that look or sound a little like it}
  @heard_words %{
    1 => [
      {"cup", ~w(cap pup)},
      {"hat", ~w(hot hit)},
      {"sit", ~w(sat sun)},
      {"red", ~w(rod bed)},
      {"map", ~w(mop tap)},
      {"fun", ~w(fan run)},
      {"log", ~w(leg dog)},
      {"pet", ~w(pot wet)},
      {"win", ~w(fin wig)},
      {"jam", ~w(ham jog)}
    ],
    2 => [
      {"then", ~w(thin when)},
      {"shop", ~w(chop ship)},
      {"bath", ~w(bat path)},
      {"chin", ~w(shin chip)},
      {"wish", ~w(fish wash)},
      {"clap", ~w(flap clip)},
      {"stick", ~w(stack sick)},
      {"grab", ~w(crab grub)},
      {"rush", ~w(rash much)},
      {"black", ~w(block back)}
    ],
    3 => [
      {"made", ~w(mad make)},
      {"hope", ~w(hop home)},
      {"bite", ~w(bit bike)},
      {"shark", ~w(sharp shirt)},
      {"could", ~w(cold cloud)},
      {"they", ~w(them then)},
      {"train", ~w(trap tree)},
      {"light", ~w(late list)},
      {"goat", ~w(got gate)},
      {"were", ~w(where went)}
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
       "Hot and cold are opposites."},
      {"Which one is a tool?", "hammer", ~w(cake sock cow), "A hammer is a tool."},
      {"Which word is a shape?", "circle", ~w(happy milk jump), "A circle is a round shape."},
      {"Which one can you ride?", "bike", ~w(cup lamp sock), "You can ride a bike."},
      {"Which one is part of your body?", "elbow", ~w(pillow jacket window),
       "Your elbow is where your arm bends."},
      {"Which word names a feeling?", "sad", ~w(green walk nine), "Sad is a way you can feel."},
      {"Which word is the opposite of \"day\"?", "night", ~w(sun week morning),
       "Day and night are opposites."},
      {"Which word is the opposite of \"open\"?", "shut", ~w(wide door new),
       "Something shut is not open."},
      {"Which word is the opposite of \"wet\"?", "dry", ~w(rain cold soft),
       "Wet and dry are opposites."}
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
       "The others are tools. A pillow isn't."},
      {"Which word means the same as \"small\"?", "tiny", ~w(huge heavy tall),
       "Something tiny is small."},
      {"Which word means the same as \"mad\"?", "angry", ~w(sleepy kind funny),
       "Angry is another word for mad."},
      {"Which word means the same as \"jump\"?", "hop", ~w(sit crawl rest), "To hop is to jump."},
      {"Which word means the same as \"gift\"?", "present", ~w(cake game party),
       "Present is another word for gift."},
      {"Which word is the opposite of \"early\"?", "late", ~w(soon first new),
       "Early and late are opposites."},
      {"Which word is the opposite of \"laugh\"?", "cry", ~w(smile talk joke),
       "Laugh and cry are opposites."},
      {"Which word is the opposite of \"strong\"?", "weak", ~w(big brave hard),
       "Something weak is not strong."},
      {"Which one does not belong with the others?", "banana", ~w(red blue green),
       "The others are colors. A banana is a fruit."}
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
       "Gentle means soft and careful."},
      {"Which sentence uses \"light\" to mean not heavy?", "The feather is light.",
       ["Turn on the light.", "The light is too bright.", "I see a light."],
       "A feather is easy to lift, so it's light."},
      {"Which sentence uses \"ring\" to mean something you wear?",
       "She has a gold ring on her finger.",
       ["I heard the bell ring.", "The phone will ring soon.", "Ring the bell."],
       "You wear a ring on your finger. The others are about a sound."},
      {"Which sentence uses \"wave\" to mean water?", "A big wave hit the sand.",
       ["Wave to your friend.", "I wave good-bye.", "She will wave at us."],
       "Waves in the sea hit the sand. The others are about moving your hand."},
      {"Which word means \"a little bit wet\"?", "damp", ~w(soaked dusty frozen),
       "Something damp is a little wet. Something soaked is very wet."},
      {"Which word means \"to look at something for a long time\"?", "stare",
       ~w(blink glance whisper), "To stare is to keep looking. To glance is to look quickly."},
      {"Which word means \"to walk very quietly\"?", "tiptoe", ~w(stomp gallop march),
       "You tiptoe when you don't want to be heard."},
      {"What does it mean to \"share\" a snack?", "To give some to a friend",
       ["To eat it all", "To hide it", "To drop it"],
       "When you share, someone else gets some too."},
      {"What does it mean if a room is \"crowded\"?", "It is full of people",
       ["It is very dark", "It is very clean", "It is empty"], "A crowd is a lot of people."},
      {"What is a \"nibble\"?", "A tiny bite", ["A loud noise", "A long nap", "A big jump"],
       "To nibble is to take tiny bites."}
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
      {"The cow lives on a ___.", "farm", ~w(cup boat star), "Cows live on farms."},
      {"The dog wags his ___.", "tail", ~w(cup bed book), "Dogs wag their tails."},
      {"I sleep in my ___.", "bed", ~w(soup sink cup), "A bed is for sleeping."},
      {"We read a ___.", "book", ~w(milk sock bath), "A book has words to read."},
      {"The sun is ___.", "hot", ~w(wet cold green), "The sun is very hot."},
      {"A bird made a ___ in the tree.", "nest", ~w(car lake shoe), "Birds make nests."},
      {"I drink ___ with my lunch.", "milk", ~w(sand rocks paper),
       "Milk is something you drink."},
      {"Kick the ___ to me.", "ball", ~w(rain moon lake), "You can kick a ball."},
      {"The frog can ___.", "hop", ~w(sew write drive), "Frogs hop."},
      {"I wash my hands with ___.", "soap", ~w(mud jam sand), "Soap gets your hands clean."}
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
       "\"Three\" means more than one, so it's \"birds\"."},
      {"We ___ playing a game right now.", "are", ~w(is am was), "\"We\" goes with \"are\"."},
      {"She ___ a new bike.", "has", ~w(have having are), "\"She\" goes with \"has\"."},
      {"The mouse is small, ___ the elephant is big.", "but", ~w(because under if),
       "\"But\" shows how they're different."},
      {"The fish swims ___ the water.", "in", ~w(and so if),
       "\"In\" tells where the fish swims."},
      {"Do you want milk ___ juice?", "or", ~w(but so because), "\"Or\" lets you choose one."},
      {"Tomorrow we ___ go to the zoo.", "will", ~w(did was has),
       "Tomorrow hasn't come yet, so the word is \"will\"."},
      {"The ___ are in the nest.", "eggs", ~w(egg sky rain),
       "\"Are\" means more than one, so it's \"eggs\"."},
      {"Last night I ___ a funny dream.", "had", ~w(have has having),
       "Last night is over, so the word is \"had\"."},
      {"We wait ___ the bus comes.", "until", ~w(under of with),
       "\"Until\" tells how long we wait."}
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
       "Being careful keeps the glass safe."},
      {"My shoes got muddy, so I ___ them.", "cleaned", ~w(ate sang planted),
       "You clean things that are muddy."},
      {"The baby bird was ___ to fly, so it stayed in the nest.", "unable", ~w(ready able happy),
       "\"Unable\" means not able. That's why it stayed."},
      {"Of all the dogs, Max is the ___.", "smallest", ~w(small smaller smalls),
       "Use \"smallest\" when you compare more than two."},
      {"After the storm, a ___ came out in the sky.", "rainbow", ~w(puddle blanket sandwich),
       "You can see a rainbow in the sky after rain."},
      {"The library was so ___ that I could hear the clock tick.", "silent",
       ~w(noisy crowded bright), "You can only hear a clock tick when it's very quiet."},
      {"I looked everywhere, but I could not ___ my book.", "find", ~w(found finding finds),
       "After \"could not\", use \"find\"."},
      {"If you mix blue and yellow paint, you ___ green.", "get", ~w(gets getting gotten),
       "\"You\" goes with \"get\"."},
      {"The puppy ___ behind the couch because it was scared.", "hid", ~w(danced giggled sang),
       "Puppies may hide when they're scared."}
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

  @snow %{
    title: "Snow Day",
    lines: [
      "Lin woke up and saw snow.",
      "She put on her boots and hat.",
      "She made a snowman with Grandpa.",
      "They gave it a carrot nose.",
      "Then they went in and drank hot cocoa."
    ]
  }
  @seed %{
    title: "Max's Seed",
    lines: [
      "Max put a seed in a pot.",
      "He gave it water and sun.",
      "For days, nothing grew.",
      "\"I will wait,\" said Max.",
      "One day, he saw a little green leaf!"
    ]
  }
  @mitten %{
    title: "The Lost Mitten",
    lines: [
      "Ava lost one blue mitten.",
      "She looked under her bed.",
      "She looked in her bag.",
      "Her dog Bo had it in his bed!",
      "Ava laughed and gave Bo a hug."
    ]
  }
  @boat %{
    title: "Omar's Boat",
    lines: [
      "Omar made a boat out of paper.",
      "He put it in the pond.",
      "The boat got wet and sank.",
      "Omar got a piece of wood.",
      "\"This boat will float,\" he said."
    ]
  }
  @new_school %{
    title: "The First Day",
    lines: [
      "It was Zoe's first day at a new school.",
      "She was scared and held Mom's hand tight.",
      "A girl named Kim sat next to her.",
      "\"Do you want to play?\" asked Kim.",
      "Zoe smiled and let go of Mom's hand."
    ]
  }
  # These have longer sentences, for children who are ready for Star Reading.
  @lemonade %{
    title: "The Lemonade Stand",
    lines: [
      "Nia and Leo wanted to buy a gift for Mom.",
      "But they had no money, so they sold lemonade.",
      "Leo squeezed the lemons. Nia made a big sign.",
      "It was a hot day, so many people came.",
      "That night, they gave Mom yellow flowers."
    ]
  }
  @little_bird %{
    title: "Little Bird",
    lines: [
      "Little Bird wanted to fly, but she was afraid.",
      "\"What if I fall?\" she asked Mother Bird.",
      "\"I will be right here,\" said Mother Bird.",
      "Little Bird flapped her wings and jumped.",
      "\"Look at me! I can fly!\" she said."
    ]
  }

  @baker %{
    title: "Warm Bread",
    lines: [
      "The shop opens at six.",
      "It smells so good!",
      "People line up at the door.",
      "\"Good morning, baker,\" they say to me.",
      "They all want warm bread."
    ]
  }
  @swim %{
    title: "Swim Class",
    lines: [
      "The pool is cold.",
      "We kick and kick.",
      "\"Good job, Rosa!\" my teacher says to me.",
      "Then we float on our backs.",
      "Swimming is fun!"
    ]
  }
  @new_home %{
    title: "My New Home",
    lines: [
      "The house is big and warm.",
      "It has a soft bed.",
      "I wag my tail when Tim comes home.",
      "Tim gives me a bone.",
      "What a good day!"
    ]
  }

  @snail %{
    title: "Snail",
    lines: ["Little snail,", "Slow and small,", "Climbs up, up, up", "The garden wall."]
  }
  @rain_song %{
    title: "Rain Song",
    lines: [
      "Drip, drop,",
      "Hear it plop.",
      "",
      "Splash, splish,",
      "Like a fish.",
      "",
      "Out comes the sun,",
      "Time to run!"
    ]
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
       [1], nil},
      {@snow, "What did they use for the snowman's nose?", {"A carrot", "🥕"},
       [{"An apple", "🍎"}, {"A banana", "🍌"}, {"Corn", "🌽"}], [3], nil},
      {@seed, "What did Max put in the pot?", "A seed", ["A rock", "A toy", "A bug"], [0], nil},
      {@mitten, "What did Ava lose?", "A mitten", ["A hat", "A shoe", "A book"], [0], nil},
      {@mitten, "Which word tells how the mitten looks?", "blue", ["lost", "under", "bag"], [0],
       "Blue is a color, so it tells how the mitten looks."},
      {@boat, "What is Omar's first boat made of?", "Paper", ["Rocks", "Glass", "Wood"], [0],
       nil},
      {@new_school, "Who sits next to Zoe?", "Kim", ["The teacher", "Her brother", "Her dad"],
       [2], nil},
      {@lemonade, "What did Nia make?", "A sign", ["A cake", "A hat", "A card"], [2], nil},
      {@little_bird, "What does Little Bird want to do?", "Fly", ["Swim", "Sleep", "Dig"], [0],
       nil},
      {@snail, "What does the snail climb?", "A wall", ["A tree", "A hill", "A chair"], [2, 3],
       nil},
      {@rain_song, "What comes out at the end of the poem?", {"The sun", "☀️"},
       [{"The moon", "🌙"}, {"A frog", "🐸"}, {"A star", "⭐"}], [6], nil}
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
       "A stanza is a group of lines. There are no spaces here, so it's all 1 group."},
      {@snow, "What does Lin do before she makes the snowman?", "Puts on her boots",
       ["Drinks cocoa", "Finds a carrot", "Goes to school"], [1, 2], nil},
      {@seed, "What happens at the end of the story?", "A leaf grows",
       ["The pot breaks", "Max gets a new pot", "Max stops waiting"], [4], nil},
      {@mitten, "Where was the mitten?", "In Bo's bed",
       ["In Ava's bag", "Under Ava's bed", "At school"], [3], nil},
      {@boat, "What is the problem in the story?", "The boat sinks",
       ["Omar falls in the pond", "Omar has no paper", "The pond is dry"], [2], nil},
      {@new_school, "What does Kim ask Zoe to do?", "Play",
       ["Eat lunch", "Go home", "Read a book"], [3], nil},
      {@lemonade, "Why do Nia and Leo sell lemonade?", "To buy a gift",
       ["To make friends", "To cool off", "Mom told them to"], [0, 1], nil},
      {@lemonade, "What does Leo do to help?", "Squeezes the lemons",
       ["Makes the sign", "Picks the flowers", "Cuts the grass"], [2], nil},
      {@little_bird, "Why is Little Bird afraid?", "She might fall",
       ["It is dark", "She is lost", "A cat is near"], [1], nil},
      {@rain_song, "Which words in the poem sound like falling rain?", "Drip, drop",
       ["Like a fish", "Time to run", "Out comes the sun"], [0],
       "Say \"drip, drop\" out loud. It sounds like rain."},
      {@nap, "Which sentence tells why Pip didn't nap on the chair?", "The chair is too hard.",
       ["The box is too small.", "Pip naps on Mom's lap."], [3],
       "It tells what was wrong with the chair."},
      {@mitten, "Which sentence shows that Ava is happy?", "Ava laughed and gave Bo a hug.",
       ["She looked under her bed.", "She looked in her bag."], [4],
       "People laugh and hug when they're happy."},
      {@boat, "Which sentence tells the problem in the story?", "The boat got wet and sank.",
       ["He put it in the pond.", "Omar got a piece of wood."], [2],
       "A boat should float, so sinking is the problem."}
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
       ["hop", "stop", "jump"], [2, 3], "\"Pool\" and \"cool\" end with the same sound."},
      {@snow, "Why do they most likely drink hot cocoa?", "To get warm",
       ["To get sleepy", "To melt the snow", "To feed the snowman"], [2, 4],
       "They were out in the cold snow, and a hot drink warms you up."},
      {@seed, "What lesson does this story teach?", "Good things can take time",
       ["Plants don't need water", "Always be first", "Never go outside"], [2, 3, 4],
       "Max had to wait for days, and then the leaf came."},
      {@mitten, "How does Ava feel when she finds the mitten?", "Happy",
       ["Angry", "Scared", "Sad"], [4], "She laughs and hugs Bo, so she's happy."},
      {@boat, "How does Omar fix his problem?", "He uses wood",
       ["He dries the paper", "He buys a new boat", "He asks Dad to help"], [3, 4],
       "Paper sank, so Omar got wood, which floats."},
      {@new_school, "How does Zoe feel in the story?", "First scared, then happy",
       ["First happy, then mad", "First sleepy, then sad", "Scared the whole time"], [1, 4],
       "She was scared at first. At the end, she smiled and let go of Mom's hand."},
      {@lemonade, "Why did so many people want lemonade?", "It was hot outside",
       ["It was free", "It was late at night", "They were hungry"], [3], nil},
      {@lemonade, "What did Nia and Leo do with the money?", "They bought flowers",
       ["They bought lemons", "They bought a toy", "They lost it"], [0, 4],
       "They wanted to buy Mom a gift, and that night they gave her flowers."},
      {@little_bird, "What does Little Bird learn?", "She can be brave",
       ["She should stay home", "Flying is bad", "Wings are heavy"], [0, 3, 4],
       "She was afraid, but she tried, and then she could fly."},
      {@snail, "Which word rhymes with \"small\" in the poem?", "wall", ["snail", "slow", "up"],
       [1, 3], "\"Small\" and \"wall\" end with the same sounds."},
      {@rain_song, "Which word rhymes with \"sun\" in the poem?", "run",
       ["fish", "drop", "splash"], [6, 7], "\"Sun\" and \"run\" end with the same sounds."},
      {@race, "Which sentence shows why Turtle won?", "Turtle was slow, but he did not stop.",
       ["Rabbit and Turtle had a race.", "Turtle won the race!"], [2],
       "Turtle kept going, so he won."},
      {@new_school, "Which sentence shows that Zoe feels better?",
       "Zoe smiled and let go of Mom's hand.",
       ["A girl named Kim sat next to her.", "It was Zoe's first day at a new school."], [4],
       "She smiled, and she didn't need to hold on anymore."},
      {@baker, "Which sentence shows who is telling the story?",
       "\"Good morning, baker,\" they say to me.",
       ["The shop opens at six.", "It smells so good!"], [3],
       "People call the person telling the story \"baker\"."},
      {@swim, "Which sentence shows who is telling the story?",
       "\"Good job, Rosa!\" my teacher says to me.", ["The pool is cold.", "Swimming is fun!"],
       [2], "The teacher calls the person telling the story \"Rosa\"."},
      {@new_home, "Which sentence shows who is telling the story?",
       "I wag my tail when Tim comes home.", ["The house is big and warm.", "What a good day!"],
       [2], "Dogs wag their tails, so a dog is telling the story."},
      {@baker, "Who is telling the story?", "A baker", ["A teacher", "A child", "A bus driver"],
       [3], "People say \"Good morning, baker\" to the person telling the story."},
      {@swim, "Who is telling the story?", "Rosa",
       ["The teacher", "Rosa's mom", "Rosa's brother"], [2],
       "The teacher says \"Good job, Rosa!\" to the person telling the story."},
      {@new_home, "Who is telling the story?", "A dog", ["Tim", "Tim's mom", "A bird"], [2, 3],
       "The one telling the story wags a tail and gets a bone."}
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

  @weather %{
    title: "My Weather Book: Contents",
    lines: ["Rain ... 3", "Snow ... 6", "Wind ... 9", "Storms ... 12"]
  }
  @spiders %{
    title: "Spiders",
    lines: [
      "Spiders have eight legs.",
      "Many spiders spin webs.",
      "The webs help them catch bugs.",
      "Spiders are not insects."
    ]
  }
  @moon %{
    title: "The Moon",
    lines: [
      "The moon goes around the Earth.",
      "It has no air, plants, or animals.",
      "Its light comes from the sun.",
      "People have walked on the moon."
    ]
  }
  @teeth %{
    title: "Healthy Teeth",
    lines: [
      "Brush your teeth two times a day.",
      "Eat foods like apples and carrots.",
      "Too much candy can hurt your teeth.",
      "See a dentist to keep them healthy."
    ]
  }
  @firefighters %{
    title: "Firefighters",
    lines: [
      "Firefighters put out fires.",
      "They wear thick coats to stay safe.",
      "They ride in a big truck.",
      "They teach people about fire safety."
    ]
  }
  @butterfly %{
    title: "From Egg to Butterfly",
    lines: [
      "First, a butterfly lays an egg.",
      "Next, a caterpillar comes out and eats leaves.",
      "Then, it makes a hard shell and rests inside.",
      "Last, it comes out as a butterfly."
    ]
  }
  @recess %{
    title: "Recess",
    lines: [
      "Recess is a time to play.",
      "Kids can run and climb.",
      "It helps them learn better in class.",
      "Every school should have more recess!"
    ]
  }
  @turtles %{
    title: "Turtles",
    lines: [
      "Turtles move slowly on land.",
      "Some turtles live on land.",
      "Some turtles live in water.",
      "All turtles lay eggs."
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
     "The sea is a place."},
    {"Owl Facts", "Which sentence tells when owls hunt?", "Most owls hunt at night.",
     ["Owls have big eyes.", "Owls eat mice.", "Many owls live in trees."],
     "Night is a time, so it tells when."},
    {"Bear Facts", "Which sentence tells how bears look?", "Many bears have brown fur.",
     ["Bears sleep in winter.", "Bears eat berries and fish.", "Bears live in the woods."],
     "Brown fur is something you can see."}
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
       [{"Food", "🍕"}, {"Pets", "🐶"}, {"Toys", "🧸"}], [1], nil},
      {@spiders, "How many legs do spiders have?", "8", ["2", "4", "6"], [0], nil},
      {@spiders, "What do many spiders spin?", "Webs", ["Nests", "Hats", "Leaves"], [1], nil},
      {@moon, "What does the moon go around?", "The Earth", ["A star", "A cloud", "A tree"], [0],
       nil},
      {@teeth, "What can hurt your teeth?", {"Candy", "🍬"},
       [{"Apples", "🍎"}, {"Carrots", "🥕"}, {"Milk", "🥛"}], [2], nil},
      {@firefighters, "What do firefighters ride in?", {"A truck", "🚒"},
       [{"A boat", "⛵"}, {"A bike", "🚲"}, {"A plane", "✈️"}], [2], nil},
      {@butterfly, "What comes out of the egg?", {"A caterpillar", "🐛"},
       [{"A bird", "🐦"}, {"A butterfly", "🦋"}, {"A frog", "🐸"}], [0, 1], nil},
      {@turtles, "How do turtles move on land?", "Slowly", ["Fast", "By flying", "By hopping"],
       [0], nil}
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
      {@contents, "Which page tells what bees eat?", "4", ["8", "12", "15"], [0], nil},
      {@spiders, "How do webs help spiders?", "They catch bugs",
       ["They keep out rain", "They make noise", "They help them swim"], [2], nil},
      {@moon, "Where does the moon's light come from?", "The sun",
       ["The stars", "The Earth", "The sea"], [2], nil},
      {@teeth, "What is this text mostly about?", "Keeping teeth healthy",
       ["Eating apples", "Making candy", "Losing a tooth"], [0, 1, 2, 3],
       "Every sentence tells about keeping your teeth healthy."},
      {@firefighters, "Why do firefighters wear thick coats?", "To stay safe",
       ["To run faster", "To look nice", "To carry water"], [1], nil},
      {@butterfly, "What happens right after the caterpillar eats leaves?",
       "It makes a hard shell", ["It lays an egg", "It turns into a bird", "It flies away"],
       [1, 2], nil},
      {@turtles, "Where do turtles live?", "On land and in water",
       ["Only on land", "Only in water", "Up in trees"], [1, 2], nil},
      {@weather, "Which page tells about snow?", "6", ["3", "9", "12"], [1], nil},
      {@weather, "Which page should you read on a windy day?", "9", ["3", "6", "12"], [2], nil}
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
       [], "Sharp spines are in the picture's labels, but not in the sentences."},
      {@moon, "Which would you not see on the moon?", "A tree", ["Rocks", "Dust", "Footprints"],
       [1], "The text says the moon has no plants, and a tree is a plant."},
      {@teeth, "Why did the author write this text?", "To teach about healthy teeth",
       ["To tell a funny story", "To sell candy", "To teach you to cook"], [0, 1, 2, 3],
       "Every sentence teaches how to take care of your teeth."},
      {@firefighters, "What does \"thick\" tell you about the coats?", "They are not thin",
       ["They are not clean", "They are not warm", "They are not big"], [1],
       "Thick is the opposite of thin."},
      {@butterfly, "How does the author tell about butterflies?", "In the order things happen",
       ["By telling a joke", "By asking questions", "By telling what is best"], [0, 1, 2, 3],
       "The words \"First\", \"Next\", \"Then\" and \"Last\" show the order."},
      {@recess, "Which sentence tells what the author thinks, not a fact?",
       "Every school should have more recess!",
       [
         "Recess is a time to play.",
         "Kids can run and climb.",
         "It helps them learn better in class."
       ], [3], "\"Should\" tells what someone thinks. Other people might not agree."},
      {@recess, "What reason does the author give for more recess?", "It helps kids learn",
       ["It is quiet", "It is short", "It makes lunch longer"], [2], nil},
      {Map.put(@turtles, :labels, {"🐢", ["hard shell", "short legs"]}),
       "What does the picture tell you that the words don't?", "Turtles have a hard shell",
       ["Turtles lay eggs", "Turtles move slowly", "Some turtles live in water"], [],
       "The hard shell is in the picture's labels, but not in the sentences."}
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
     ], ["bark"], ["have fur"], ["purr", "climb trees"]},
    {[
       %{title: "Cows", lines: ["Cows live on farms.", "They eat grass.", "They give us milk."]},
       %{
         title: "Chickens",
         lines: ["Chickens live on farms.", "They have wings.", "They lay eggs."]
       }
     ], ["eat grass", "give us milk"], ["live on farms"], ["have wings"]},
    {[
       %{
         title: "Trains",
         lines: ["Trains run on tracks.", "They carry people.", "They are fast."]
       },
       %{
         title: "Planes",
         lines: ["Planes fly in the sky.", "They carry people.", "They are fast."]
       }
     ], ["run on tracks"], ["carry people", "are fast"], ["fly in the sky"]}
  ]

  # Texts that are read aloud, so they can be a little harder to read
  @picnic %{
    title: "The Picnic",
    lines: [
      "Nora packed a picnic for Grandpa.",
      "She packed cheese, grapes, and bread.",
      "At the park, dark clouds filled the sky.",
      "Soon rain was pouring down!",
      "They ran back to the car with the basket.",
      "\"Let's have a car picnic!\" said Grandpa."
    ]
  }
  @night_noise %{
    title: "The Noise",
    lines: [
      "Sam heard a noise in the night.",
      "Scratch, scratch, scratch!",
      "He pulled the blanket over his head.",
      "Then he got his flashlight and looked.",
      "A tree branch was rubbing the window.",
      "\"It's just you!\" he said with a laugh."
    ]
  }
  @carrots %{
    title: "Carrots for Soup",
    lines: [
      "Ella and Dad planted carrots in spring.",
      "Ella watered them every day.",
      "In summer, she pulled up a tiny one.",
      "\"They need more time,\" said Dad.",
      "In fall, the carrots were long and fat.",
      "Ella and Dad made a big pot of soup."
    ]
  }
  @sore_paw %{
    title: "The Sore Paw",
    lines: [
      "I put on my white coat.",
      "A boy brings in a cat with a sore paw.",
      "I look at the paw very gently.",
      "\"There's a thorn in it,\" I say.",
      "I take it out, and the cat purrs.",
      "\"Thank you, Doctor Lee!\" says the boy."
    ]
  }
  @skating %{
    title: "Kai Learns to Skate",
    lines: [
      "Kai stepped onto the ice and fell down.",
      "\"I can't do it!\" he cried.",
      "His sister held out her hand.",
      "They went slowly, step by step.",
      "Kai fell two more times, but he got up.",
      "At last, he skated all by himself!"
    ]
  }
  @surprise %{
    title: "A Funny Day",
    lines: [
      "Everyone was very quiet today.",
      "Mom hid a box behind her back.",
      "Dad smelled like cake.",
      "\"What's going on?\" asked Maya.",
      "The lights went out. Then they came on.",
      "\"Happy birthday, Maya!\" they all yelled."
    ]
  }
  @bats %{
    title: "Bats",
    lines: [
      "Bats sleep in the day and fly at night.",
      "They hang upside down when they sleep.",
      "Many bats eat bugs. Others eat fruit.",
      "Bats are the only mammals that can fly.",
      "A baby bat is called a pup."
    ]
  }
  @bread %{
    title: "How to Make Bread",
    lines: [
      "First, the baker mixes flour and water.",
      "Next, she adds yeast to make it puffy.",
      "Then, the dough rests and grows bigger.",
      "After that, it goes into a hot oven.",
      "Soon, the shop smells like fresh bread."
    ]
  }

  # The same shape as @stories
  @listening %{
    1 => [
      {@picnic, "Who goes on the picnic with Nora?", "Grandpa",
       ["Dad", "A friend", "Her teacher"], [0], nil},
      {@night_noise, "What does Sam use to look around?", "A flashlight",
       ["A candle", "A phone", "A lamp"], [3], nil},
      {@carrots, "What did Ella and Dad plant?", {"Carrots", "🥕"},
       [{"Corn", "🌽"}, {"Apples", "🍎"}, {"Tomatoes", "🍅"}], [0], nil},
      {@sore_paw, "Which animal is hurt?", {"A cat", "🐱"},
       [{"A dog", "🐶"}, {"A bird", "🐦"}, {"A rabbit", "🐰"}], [1], nil},
      {@skating, "Who helps Kai?", "His sister", ["His mom", "His coach", "His friend"], [2],
       nil},
      {@surprise, "What did Dad smell like?", "Cake", ["Soap", "Flowers", "Fish"], [2], nil},
      {@bats, "What is a baby bat called?", "A pup", ["A cub", "A kitten", "A chick"], [4], nil},
      {@bread, "Where does the baker cook the dough?", "In an oven",
       ["In a sink", "On a rock", "In the sun"], [3], nil}
    ],
    2 => [
      {@picnic, "Why do they run to the car?", "It starts to rain",
       ["They are late", "They see a bear", "They forgot the lunch"], [3, 4], nil},
      {@night_noise, "What made the noise?", "A tree branch", ["A cat", "A mouse", "His brother"],
       [4], nil},
      {@carrots, "When were the carrots ready?", "In the fall",
       ["In the spring", "In the summer", "In the winter"], [4], nil},
      {@sore_paw, "What was wrong with the cat's paw?", "It had a thorn in it",
       ["It was cold", "It was dirty", "It was too big"], [3], nil},
      {@skating, "What happens at the end of the story?", "Kai skates by himself",
       ["Kai goes home mad", "Kai's sister falls", "The ice melts"], [5], nil},
      {@surprise, "What was the surprise?", "A birthday party",
       ["A new puppy", "A trip", "A baby brother"], [5], nil},
      {@bats, "When do bats fly?", "At night",
       ["At lunchtime", "Only in the rain", "Only in winter"], [0], nil},
      {@bread, "What does the baker do first?", "Mixes flour and water",
       ["Adds yeast", "Heats the oven", "Sells the bread"], [0], nil}
    ],
    3 => [
      {@picnic, "How does Grandpa fix the problem?", "They eat in the car",
       ["They buy umbrellas", "They go to bed", "They wait for the sun"], [5],
       "A car picnic keeps them dry, so they can still eat together."},
      {@night_noise, "How does Sam feel in the story?", "First scared, then better",
       ["First happy, then sad", "First mad, then sleepy", "Scared the whole time"], [2, 5],
       "He hid under the blanket at first. At the end, he laughed."},
      {@carrots, "What does Ella learn?", "Some things need time",
       ["Soup is hard to make", "Carrots grow on trees", "Water is bad for plants"], [3, 4],
       "The carrots were tiny in summer, but they grew when she waited."},
      {@sore_paw, "Who is telling the story?", "An animal doctor",
       ["The boy", "The cat", "A teacher"], [4, 5],
       "The one telling the story helps the cat, and the boy says \"Doctor Lee\"."},
      {@skating, "What lesson does this story teach?", "Keep trying",
       ["Stay off the ice", "Always go fast", "Never ask for help"], [4, 5],
       "Kai fell again and again, but he got up, and then he could skate."},
      {@surprise, "What is most likely in Mom's box?", "A present",
       ["A sandwich", "A broken cup", "Her shoes"], [1, 5],
       "It's Maya's birthday, and Mom hid the box, so it's most likely a present."},
      {@bats, "What can bats do that other mammals can't?", "Fly",
       ["Sleep", "Eat fruit", "Have babies"], [3], nil},
      {@bread, "What does yeast do to the bread?", "Makes it puffy",
       ["Makes it cold", "Makes it flat", "Makes it green"], [1], nil}
    ]
  }

  def skills("first"), do: @skills

  @doc "The skill for each of 27 questions, as many as on Star Early Literacy."
  def check_plan("first") do
    round = skills("first")
    round ++ round ++ round ++ @asked_most
  end

  @doc """
  A question that isn't in `seen`, which lists the oldest first. If there are
  none left, it's the one seen longest ago.
  """
  def new_question(skill, "first", level, seen) do
    last_seen = seen |> Enum.with_index(1) |> Map.new()

    question =
      skill
      |> bank(level)
      |> Enum.shuffle()
      |> Enum.min_by(&Map.get(last_seen, {&1.question, &1.answer}, 0))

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
    heard =
      for {word, wrong} <- @heard_words[level] do
        "Tap 🔊. Which word do you hear?"
        |> question(word, wrong, "Listen to the word again. Then sound out each one.")
        |> Map.put(:say_word, word)
        |> explain("\"#{word}\" is spelled #{spell(word)}.")
      end

    heard ++ picture_words(level)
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

  def bank("listening", level) do
    @listening[level]
    |> about_texts("Listen again. Each part of the text can help.")
    |> Enum.map(&Map.put(&1, :read_passages, true))
  end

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

  defp picture_words(level) do
    for {emoji, word, wrong} <- @picture_words[level] do
      "Which word goes with the picture?"
      |> question(word, wrong, "Say what the picture shows. Then sound out each word.")
      |> Map.put(:picture, {:emoji, emoji})
      |> explain(
        "This picture shows a word that's spelled #{spell(word)}. That says \"#{word}\"."
      )
    end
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
      |> with_answers(answer, wrong, hint, text.lines)
      |> Map.put(:passages, [text])
      |> Map.put(:evidence, lines)
      |> explain(explanation || "The text says, “#{Enum.join(shown, " ")}”")
    end
  end

  defp with_answers(text, {answer, _} = right, wrong, hint, _lines) do
    all = [right | wrong]

    text
    |> question(answer, Enum.map(wrong, &elem(&1, 0)), hint)
    |> Map.put(:option_pictures, Map.new(all, fn {name, emoji} -> {name, {:emoji, emoji}} end))
  end

  # Answers that are sentences from the text aren't read aloud, like the text.
  defp with_answers(text, answer, wrong, hint, lines) do
    if answer in lines,
      do: question(text, answer, wrong, hint),
      else: spoken(text, answer, wrong, hint)
  end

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
