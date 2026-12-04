import type { EngineInterface, Register } from 'claude-code'

// rex-helpers inside Rex: each background Bash command and each subagent gets a
// minimized floating pane of the caller's Rex window (bin/rex-helper) following
// its output (bin/rex-task-view, bin/rex-agent-view). Calls are never rewritten,
// so auto mode's review still covers them, and nothing is added to the prompt.
// The band above the prompt shows it is on, and /rex-helpers turns it on or off
// for this session (each new session starts on). Outside Rex it does nothing.
let inRex = false
let off = false
// Subagent id → its pane label, and → its viewer pane while a turn of it runs.
const agents = new Map<string, string>()
const panes = new Map<string, Promise<string>>()

const isOn = () => inRex && !off

// The pane's sidebar label: a few words of the call's description.
const label = (description = '') =>
  description.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 24) || 'bg'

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

  // Background commands run in Claude's shell as usual; a pane follows their output.
  on('tool.call', { tool: 'Bash' }, async ($, e, next) => {
    const ran = await next(e)
    // The result is typed {} without the engine-laid claude-code-tools types.
    const task = 'result' in ran ? (ran.result as { backgroundTaskId?: string } | undefined)?.backgroundTaskId : undefined
    if (task && isOn()) {
      await $.process.run(['rex-helper', label(e.description), '--', 'rex-task-view', task])
    }

    return ran
  })

  // Subagents run inside Claude as usual: see follow.
  on('agent.spawn', async ($, e, next) => {
    const started = await next(e)
    if ('agentId' in started && started.agentId && isOn()) {
      agents.set(started.agentId, label(e.description))
      follow($, started.agentId)
    }

    return started
  })

  on('turn.start', async ($, e, next) => {
    if (e.agentId && agents.has(e.agentId) && isOn()) {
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
    off = !off
    $.ui.invalidate('ui.render')

    return { text: off ? 'rex-helpers off' : 'rex-helpers on' }
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    if (!isOn()) {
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
