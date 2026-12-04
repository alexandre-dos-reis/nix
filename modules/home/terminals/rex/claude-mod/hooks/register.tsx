import type { EngineInterface, Register } from 'claude-code'

// rex-helpers inside Rex: puts ../rex-helpers.md in the system prompt, shows a
// band above the prompt as ponytail does, and /rex-helpers turns it on or off
// (remembered across sessions). Outside Rex it does nothing.
let inRex = false
let skill = ''

async function isOn($: EngineInterface) {
  return inRex && (await $.store.get('enabled')) !== false
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    const { exitCode } = await $.process.run(['printenv', 'REX_BLOCK']).catch(() => ({ exitCode: 1 }))
    inRex = exitCode === 0
    skill = await $.fs.read(`${$.plugin.root}/rex-helpers.md`).catch(() => '')
    await $.command.register({ name: 'rex-helpers', description: 'Turn rex-helpers (floating panes for long commands) on or off' })
    // The band is first drawn before inRex is known: draw it again now.
    $.ui.invalidate('ui.render')

    return next(e)
  })

  on('prompt.compose', async ($, e, next) => {
    const composed = await next(e)
    if (!skill || !(await isOn($))) {
      return composed
    }

    return { sections: [...composed.sections, { id: 'rex-helpers-band:skill', text: skill, scope: 'session' as const }] }
  })

  on('command.run', { command: 'rex-helpers' }, async $ => {
    if (!inRex) {
      return { text: 'rex-helpers only works in a Rex terminal ($REX_BLOCK is not set).' }
    }
    const enabled = !(await isOn($))
    await $.store.set('enabled', enabled)
    $.ui.invalidate('ui.render')

    // The system prompt already sent stays as it is; the model learns the change from this note.
    return enabled
      ? { text: 'rex-helpers on', context: [`rex-helpers is ON: follow this skill for every long command and helper agent.\n${skill}`] }
      : { text: 'rex-helpers off', context: ['rex-helpers is OFF: ignore the rex-helpers skill and run commands with your usual tools.'] }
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
