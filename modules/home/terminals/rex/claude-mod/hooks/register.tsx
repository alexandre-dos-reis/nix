import type { EngineInterface, Register } from 'claude-code'

// rex-helpers inside Rex: long Bash calls run in a minimized floating pane of the
// caller's Rex window (bin/rex-helper), and each subagent gets one following its
// transcript (bin/rex-agent-view), with no instructions in the prompt. The band
// above the prompt shows it is on, and /rex-helpers turns it on or off
// (remembered across sessions). Outside Rex it does nothing.
let inRex = false
// Subagent id → its pane label, and → its viewer pane while a turn of it runs.
const agents = new Map<string, string>()
const panes = new Map<string, Promise<string>>()

async function isOn($: EngineInterface) {
  return inRex && (await $.store.get('enabled')) !== false
}

const quote = (s: string) => `'${s.replaceAll("'", `'\\''`)}'`

// The pane's sidebar label: a few words of the call's description.
const label = (description = '') =>
  description.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 24) || 'bg'

// Claude still gets the exit status and the output tail; the pane stays open on failure.
export const wrap = (command: string, description?: string) =>
  `id=$(rex-helper ${quote(label(description))} -- bash -c ${quote(command)}) || exit; ` +
  `rex wait "$id"; s=$?; rex capture -b "$id" --trim | tail -n 200; ` +
  `[ $s = 0 ] && rex block close "$id"; exit $s`

// Subagents: a pane follows the transcript live during each turn, so a subagent
// that SendMessage wakes later gets a pane again.
function follow($: EngineInterface, agentId: string) {
  if (panes.has(agentId)) {
    return
  }
  // Set before any await: spawn and turn.start may both ask for the first turn.
  panes.set(agentId, (async () => {
    const { transcriptPath } = await $.session.info()
    const file = `${transcriptPath.replace(/\.jsonl$/, '')}/subagents/agent-${agentId}.jsonl`
    const { stdout } = await $.process.run(['rex-helper', agents.get(agentId)!, '--', 'rex-agent-view', file])

    return stdout.trim()
  })())
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const { exitCode } = await $.process.run(['printenv', 'REX_BLOCK']).catch(() => ({ exitCode: 1 }))
    inRex = exitCode === 0
    await $.command.register({ name: 'rex-helpers', description: 'Run background commands in Rex floating panes, on or off' })
    // The band is first drawn before inRex is known: draw it again now.
    $.ui.invalidate('ui.render')

    return next(e)
  })

  // Long commands: sent to the background, or given a timeout over 2 minutes.
  on('tool.call', { tool: 'Bash' }, async ($, e, next) =>
    (e.run_in_background || (e.timeout ?? 0) > 120_000) && (await isOn($))
      ? next({ ...e, command: wrap(e.command, e.description) })
      : next(e),
  )

  // Subagents run inside Claude as usual: see follow.
  on('agent.spawn', async ($, e, next) => {
    const started = await next(e)
    if ('agentId' in started && started.agentId && (await isOn($))) {
      agents.set(started.agentId, label(e.description))
      follow($, started.agentId)
    }

    return started
  })

  on('turn.start', async ($, e, next) => {
    if (e.agentId && agents.has(e.agentId) && (await isOn($))) {
      follow($, e.agentId)
    }

    return next(e)
  })

  on('turn.complete', async ($, e, next) => {
    const pane = e.agentId && panes.get(e.agentId)
    if (pane) {
      panes.delete(e.agentId!)
      await $.process.run(['rex', 'block', 'close', await pane]).catch(() => undefined)
    }

    return next(e)
  })

  on('command.run', { command: 'rex-helpers' }, async $ => {
    if (!inRex) {
      return { text: 'rex-helpers only works in a Rex terminal ($REX_BLOCK is not set).' }
    }
    const enabled = !(await isOn($))
    await $.store.set('enabled', enabled)
    $.ui.invalidate('ui.render')

    return { text: enabled ? 'rex-helpers on' : 'rex-helpers off' }
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    if (!(await isOn($))) {
      return next(e)
    }
    const { Box, Text } = $.ui.resolve(e)

    return (
      <Box>
        <Text color="green">● rex-helpers</Text>
      </Box>
    )
  })
}
