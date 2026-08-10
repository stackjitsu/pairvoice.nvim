vim.opt.runtimepath:append(vim.fn.getcwd())

local failures = 0
local function eq(name, actual, expected)
  if vim.inspect(actual) ~= vim.inspect(expected) then
    failures = failures + 1
    print('FAIL ' .. name .. ': expected ' .. vim.inspect(expected) .. ' got ' .. vim.inspect(actual))
  else
    print('ok ' .. name)
  end
end

require('pairvoice').setup({ voice = { enabled = false } })

local parser = require('pairvoice.parser')
eq('parse @ai', parser.parse_ai_comment('-- @ai review this').instruction, 'review this')
eq('parse @ai colon', parser.parse_ai_comment('# @ai: test it').instruction, 'test it')
eq('parse deep mode', parser.parse_ai_comment('-- @ai brainstorm: architecture').mode, 'deep')
eq('ignore non-ai', parser.parse_ai_comment('-- hello'), nil)

local schema = require('pairvoice.schema')
local valid, err = schema.validate(vim.json.encode({
  should_speak = true,
  priority = 'high',
  confidence = 0.9,
  mode = 'alert',
  spoken_summary = 'Possible nil bug here.',
  spoken = 'Possible nil bug here.',
  details = 'Grounded detail.',
  suggestion = 'Add a guard.',
  evidence = {{ line = 4, reason = 'diagnostic says maybe nil' }},
}), { max_spoken_words = 25 })
eq('schema valid no err', err, nil)
eq('schema priority', valid.priority, 'high')

local invalid = schema.validate('{bad json')
eq('schema invalid', invalid, nil)

local behavior = require('pairvoice.behavior')
local state = require('pairvoice.state')
state.voice_enabled = true
local can, key = behavior.should_speak('proactive', valid)
eq('behavior can speak', can, true)
behavior.mark_spoken(valid, key)
local can2 = behavior.should_speak('proactive', valid)
eq('behavior dedupes', can2, false)

if failures > 0 then
  vim.cmd('cq')
else
  vim.cmd('qa')
end
