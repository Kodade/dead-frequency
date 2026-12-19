// Illustrative timings only. The displacement matches Study.WRECK in scripts/study.gd.
const $ = selector => document.querySelector(selector)
const distance = Math.hypot(5, -1, -1)
const speed = 5
const arrival = distance / speed
const dialRange = 8
const dialRadius = 80
const contact = [980, 146]
const origin = [555, 358]
const dx = contact[0] - origin[0]
const dy = (contact[1] - origin[1]) / 0.75
const scale = Math.hypot(dx, dy) / distance
const time = $('#time')
const reduced = matchMedia('(prefers-reduced-motion: reduce)')
let animation
let audio
let output

function ticks() {
  const segments = []
  for (let i = 0; i < 60; i++) {
    const a = i * Math.PI / 30
    const point = r => [Math.cos(a) * r, Math.sin(a) * r].join(' ')
    segments.push('M' + point(i % 5 ? 89 : 83) + 'L' + point(93))
  }
  $('#ticks').setAttribute('d', segments.join(' '))
  $('#gauge').setAttribute('d', Array.from({ length: 21 }, (_, i) =>
    'M0 ' + (90 + i * 10) + 'h-' + (i % 5 ? 9 : 20)).join(' '))
  const k = dialRadius / (dialRange * scale)
  $('#blip').setAttribute('transform', 'translate(' + dx*k + ' ' + dy*k + ')')
}

function render(ms) {
  const t = ms / 1000
  const radius = speed * t
  const age = t - arrival
  const visible = age >= 0 && age < 4
  const stale = visible && age >= 2
  const sweeping = radius > 0 && radius <= dialRange
  const range = distance.toFixed(1) + ' M'

  time.value = ms
  $('#readout').textContent = t.toFixed(2) + ' s'
  $('svg').classList.toggle('stale', stale)
  for (const id of ['#blip', '#contact']) $(id).style.display = visible ? '' : 'none'
  $('#mode').textContent = visible ? (stale ? 'STALE RETURN' : 'LAST RETURN') : (age < 0 ? 'PING OUT' : 'NO RETURN')
  $('#range').textContent = visible ? range : '—.— M'
  $('#age').textContent = visible ? 'AGE ' + age.toFixed(1) + ' S' : (age < 0 ? 'SCANNING' : 'LISTENING')
  $('#tag').textContent = (stale ? 'STALE  ' : 'RETURN  ') + range
  $('#pulse').setAttribute('r', sweeping ? radius * dialRadius / dialRange : 0)
  $('#wave').style.display = sweeping && !reduced.matches ? '' : 'none'
  $('#wave').style.opacity = Math.min(1, (dialRange - radius) / 2)
  document.querySelectorAll('#wave circle').forEach((circle, i) =>
    circle.setAttribute('r', Math.max(0, radius * scale - (i === 2 ? 11 : 0))))
  const message = age < 0 ? 'Pulse travelling. No contact yet.'
    : stale ? 'Stale return. The broken diamond marks the last measurement.'
    : visible ? 'Contact at 5.2 m. The solid diamond marks a sample taken when the pulse reached the wreck.'
    : 'Return expired. The last sample has cleared.'
  if ($('[role=status]').textContent !== message) $('[role=status]').textContent = message
}

function tone(frequency) {
  if (!audio || $('#mute').getAttribute('aria-pressed') !== 'true') return
  const oscillator = audio.createOscillator()
  const envelope = audio.createGain()
  const start = audio.currentTime
  oscillator.frequency.value = frequency
  envelope.gain.setValueAtTime(0, start)
  envelope.gain.linearRampToValueAtTime(0.065, start + 0.009)
  envelope.gain.exponentialRampToValueAtTime(0.0001, start + 0.6)
  oscillator.connect(envelope).connect(output)
  oscillator.start()
  oscillator.stop(start + 0.62)
}

function ping() {
  cancelAnimationFrame(animation)
  const start = performance.now()
  let heard = false
  tone(670)
  function frame(now) {
    const ms = Math.min(Number(time.max), Math.max(0, Math.round(now - start)))
    if (!heard && ms >= arrival * 1000) {
      tone(1040)
      heard = true
    }
    render(ms)
    if (ms < Number(time.max)) animation = requestAnimationFrame(frame)
  }
  frame(start)
}

$('#play').onclick = ping
$('#mute').onclick = () => {
  if (!audio) {
    audio = new AudioContext()
    output = audio.createGain()
    output.connect(audio.destination)
  }
  const on = $('#mute').getAttribute('aria-pressed') !== 'true'
  if (on) audio.resume()
  output.gain.setTargetAtTime(on ? 1 : 0, audio.currentTime, 0.005)
  $('#mute').textContent = on ? 'Sound on' : 'Sound off'
  $('#mute').setAttribute('aria-pressed', String(on))
}
function scrub(ms) {
  cancelAnimationFrame(animation)
  render(Number(ms))
}
time.oninput = () => scrub(time.value)
document.querySelectorAll('[data-ms]').forEach(button => {
  button.onclick = () => scrub(button.dataset.ms)
})
document.addEventListener('keydown', event => {
  if (event.code !== 'Space' || event.target.closest('button,input')) return
  event.preventDefault()
  if (!event.repeat) ping()
})
document.addEventListener('visibilitychange', () => {
  if (document.hidden) cancelAnimationFrame(animation)
})
ticks()
render(Number(time.value))
