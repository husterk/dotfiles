const ESC = '\u001b'
const sgr = (code) => `${ESC}[${code}m`
const RESET = sgr(0)
const DIM = sgr(2)
const RED = sgr(31)
const GREEN = sgr(32)
const YELLOW = sgr(33)
const CYAN = sgr(36)

const MARKS = {
  running: GREEN + '●' + RESET,
  waiting: YELLOW + '◐' + RESET,
  completed: DIM + '✓' + RESET,
  failed: RED + '✗' + RESET,
  killed: RED + '✗' + RESET,
}

export function shortModel(model) {
  return model.replace(/^[a-z]+\.anthropic\./, '').replace(/^anthropic\./, '').replace(/^claude-/, '')
}

function thousands(n) {
  return n >= 1000 ? Math.floor(n / 1000) + 'k' : String(n)
}

function duration(seconds) {
  const s = Math.floor(seconds)
  if (s < 60) return s + 's'
  if (s < 3600) return Math.floor(s / 60) + 'm'
  return Math.floor(s / 3600) + 'h' + Math.floor((s % 3600) / 60) + 'm'
}

function startSeconds(startTime) {
  if (typeof startTime === 'number') return startTime > 1e12 ? startTime / 1000 : startTime
  if (typeof startTime === 'string') {
    const parsed = Date.parse(startTime)
    if (!Number.isNaN(parsed)) return parsed / 1000
    const n = Number(startTime)
    if (!Number.isNaN(n)) return n > 1e12 ? n / 1000 : n
  }
  return null
}

export function rowBody(agent, nowMs) {
  const mark = MARKS[agent.status] ?? DIM + '○' + RESET
  const label = agent.description || agent.label || agent.name || agent.type || 'agent'
  const parts = [mark + ' ' + CYAN + label + RESET]

  const modelEffort = [agent.model ? shortModel(agent.model) : '', agent.effort == null ? '' : String(agent.effort)]
    .filter(Boolean)
    .join('·')
  if (modelEffort) parts.push(DIM + modelEffort + RESET)

  const tokens = agent.tokenCount ?? 0
  const window = agent.contextWindowSize ?? 0
  if (window > 0 && tokens > 0) {
    const pct = Math.floor((tokens * 100) / window)
    const color = pct >= 90 ? RED : pct >= 70 ? YELLOW : DIM
    parts.push(DIM + thousands(tokens) + ' · ' + RESET + color + pct + '%' + RESET)
  }

  if (agent.status === 'running' || agent.status === 'waiting') {
    const start = startSeconds(agent.startTime)
    const elapsed = start == null ? -1 : nowMs / 1000 - start
    if (elapsed >= 0) parts.push(DIM + duration(elapsed) + RESET)
  }

  return parts.join('  ')
}
