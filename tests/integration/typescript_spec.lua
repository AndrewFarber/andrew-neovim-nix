-- Run in tests/fixtures/typescript, with node and its node_modules
require('helpers').review_workflow({
  language = 'TypeScript',
  server = 'vtsls',
  file = 'src/greet.ts',
  cursor = { 11, 16 },
  tests = { 'welcome::greets in english', 'welcome::works via a helper' },
  passed = 2,
  breakpoint = { 'src/greet.ts', 12 },
})
