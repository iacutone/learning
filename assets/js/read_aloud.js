// Reads questions aloud with the device's own voice.
//
// A button's data-say holds a list of things to say. After the first, each one
// is an answer, which lights up while it's read. The first may be a list, such
// as the lines of a story and then the question.

const synth = window.speechSynthesis
let current = []

const clearHighlight = () =>
  document.querySelectorAll(".being-read").forEach(el => el.classList.remove("being-read"))

function stop() {
  current = []
  if (synth.speaking || synth.pending) synth.cancel()
  clearHighlight()
}

function read(button) {
  const answers = button.closest(".card")?.querySelectorAll(".answer-btn") || []

  // Keeping these in `current` stops Safari from dropping them mid-sentence.
  const parts = JSON.parse(button.dataset.say).flatMap((item, index) =>
    [item].flat().map(text => ({text, index})))
  const queue = parts.map(({text, index}, position) => {
    const speech = new SpeechSynthesisUtterance(text)
    speech.lang = "en-US"
    speech.rate = 0.9
    speech.onstart = () => {
      if (current !== queue) return
      clearHighlight()
      if (index > 0) answers[index - 1]?.classList.add("being-read")
    }
    speech.onend = () => {
      if (current === queue && position === queue.length - 1) clearHighlight()
    }
    return speech
  })

  current = queue
  queue.forEach(speech => synth.speak(speech))
}

export default function setupReadAloud() {
  if (!synth) {
    document.documentElement.classList.add("no-speech")
    return
  }

  // Any other button, such as an answer, stops the voice. Safari only allows
  // speech that starts directly from a tap, so this can't go via the server.
  window.addEventListener("click", event => {
    const button = event.target.closest("button, a")
    if (!button) return
    stop()
    if (button.dataset.say) read(button)
  }, true)
  window.addEventListener("phx:page-loading-start", stop)
  window.addEventListener("pagehide", stop)
}
