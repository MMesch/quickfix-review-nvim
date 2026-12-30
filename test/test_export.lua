-- Tests for Markdown export paths
local test_helper = dofile('test/init.lua')
local assert = dofile('test/assertions.lua')
local config = require('quickfix-review.config')
local export = require('quickfix-review.export')

print('\nRunning export tests...')

test_helper.setup_test_environment()
local test_file = test_helper.create_test_file('first line\nsecond line\n')
local absolute_path = vim.fn.getcwd() .. '/' .. test_file
vim.fn.setqflist({
  {
    filename = absolute_path,
    lnum = 1,
    col = 2,
    end_lnum = 2,
    end_col = 5,
    text = '[QUESTION] Example',
  },
})

local function check_export_path(opts, expected_path)
  config.setup(opts)
  local markdown = export.to_markdown(vim.fn.getqflist(), config.options)
  local lines = vim.split(markdown, '\n')
  local expected_comment = string.format('1. **[QUESTION]** `%s:1:2-2:5` - Example', expected_path)
  assert.equals(lines[#lines], expected_comment, 'exported comment')
end

assert.run_test('export uses relative paths by default', function()
  check_export_path({}, test_file)
end)

assert.run_test('export uses relative paths when absolute paths are disabled', function()
  check_export_path({ export = { absolute_paths = false } }, test_file)
end)

assert.run_test('export uses absolute paths when enabled', function()
  check_export_path({ export = { absolute_paths = true } }, absolute_path)
end)

test_helper.cleanup_test_environment()

return assert
