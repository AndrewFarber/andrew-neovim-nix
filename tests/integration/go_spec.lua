-- Run in tests/fixtures/go, with go on PATH
require('helpers').review_workflow({
  language = 'Go',
  server = 'gopls',
  file = 'greet.go',
  cursor = { 11, 6 },
  tests = { 'TestSub::"english"', 'TestViaHelper', 'TestWelcome' },
  -- The subtest's parent TestSub passes too; TestUnrelated doesn't run
  passed = 4,
  breakpoint = { 'greet.go', 12 },
})
