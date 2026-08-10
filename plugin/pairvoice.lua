if vim.g.loaded_pairvoice == 1 then
  return
end
vim.g.loaded_pairvoice = 1

vim.api.nvim_create_user_command('Pair', function()
  require('pairvoice.commands').ask()
end, {})

vim.api.nvim_create_user_command('PairAsk', function()
  require('pairvoice.commands').ask()
end, {})

vim.api.nvim_create_user_command('PairReviewNow', function()
  require('pairvoice.commands').review_now()
end, {})

vim.api.nvim_create_user_command('PairVoiceOn', function()
  require('pairvoice').voice_on()
end, {})

vim.api.nvim_create_user_command('PairVoiceOff', function()
  require('pairvoice').voice_off()
end, {})

vim.api.nvim_create_user_command('PairStopSpeaking', function()
  require('pairvoice.voice').stop()
end, {})

vim.api.nvim_create_user_command('PairRepeat', function()
  require('pairvoice').repeat_last()
end, {})
