-- Run in tests/fixtures/python, with python + pytest on PATH
require('helpers').review_workflow({
  language = 'Python',
  server = 'ty',
  file = 'app/greet.py',
  cursor = { 18, 4 },
  tests = { 'TestGrouped::test_in_class', 'test_via_helper', 'test_welcome_english', 'test_welcome_french' },
  passed = 4,
  breakpoint = { 'app/greet.py', 19 },
})
