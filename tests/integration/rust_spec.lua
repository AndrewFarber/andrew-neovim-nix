-- Run in tests/fixtures/rust, with cargo, rustc and a C linker on PATH
require('helpers').review_workflow({
  language = 'Rust',
  server = 'rust-analyzer',
  file = 'src/lib.rs',
  cursor = { 13, 7 },
  tests = { 'tests::via_helper', 'tests::welcome_english' },
  passed = 2,
  breakpoint = { 'src/lib.rs', 14 },
})
