import { rowBody } from './row.js'

// Claude Code redraws an agent row only when its props change, and the clock is not a prop,
// so a waiting agent's elapsed time would stay frozen without a timer.
export const REDRAW_MS = 5000

export function register(on) {
  on('session.start', async ($, e, next) => {
    $.clock.every(REDRAW_MS, () => $.ui.invalidate('ui.render'))
    return next(e)
  })

  on('ui.render', { component: 'AgentRow' }, async ($, e, next) => {
    return next({ ...e, props: { ...e.props, body: rowBody(e.props, await $.clock.now()) } })
  })
}
