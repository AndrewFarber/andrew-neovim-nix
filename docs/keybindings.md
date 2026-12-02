# Neovim Shortcuts

The leader key is `<Space>`. Press it (or `g`, `]`, `[`) and wait for
which-key to list what follows, or press `<leader>/` to search every keymap.
Neovim's own defaults not listed here still work.

## Editing

| Shortcut | Name | Description |
|----------|------|-------------|
| `<Esc>` | Clear Highlights | Clear search highlights in normal mode |
| `x` / `X` | Delete Character | Delete character without copying to register |
| `<C-d>` / `<C-u>` | Page Down / Up | Scroll half a page and center the cursor |
| `<` / `>` (visual) | Outdent / Indent | Adjust indentation and keep the selection |
| `p` (visual) | Paste | Paste over the selection without yanking it |
| `<A-j>` / `<A-k>` | Move Line | Move the current line or selection down / up |
| `ys{motion}{char}` | Surround Add | Surround a motion, e.g. `ysiw"` |
| `ds{char}` / `cs{old}{new}` | Surround Delete / Change | Delete or change surrounding pair |
| `S` (visual) | Surround Selection | Surround the selection |
| `<leader>cf` | Format | Format the buffer or selection (conform) |

## Windows

| Shortcut | Name | Description |
|----------|------|-------------|
| `<C-h/j/k/l>` | Window Move | Move to the window left / below / above / right |
| `<leader>sv` / `<leader>sh` | Split | Vertical / horizontal split |
| `]q` / `[q` | Quickfix | Next / previous quickfix item, centered |

## Navigation

| Shortcut | Name | Description |
|----------|------|-------------|
| `s` | Flash Jump | Label-based jump to any visible position |
| `S` | Flash Treesitter | Select a treesitter node with labels (normal, operator) |
| `<C-s>` (cmdline) | Toggle Flash | Toggle flash labels in `/` search |
| `<leader>e` | File Explorer | Open Oil in the current file's directory |
| `<leader>ma` | Harpoon Add | Bookmark the current file |
| `<leader>ml` | Harpoon List | Open the harpoon bookmarks menu |
| `<leader>1-5` | Harpoon Jump | Jump to harpoon mark 1 through 5 |

## Treesitter textobjects

Select with `v`, or combine with an operator (`daf`, `cia`, `yic`).

| Shortcut | Name | Description |
|----------|------|-------------|
| `af` / `if` | Function | Outer / inner function |
| `ac` / `ic` | Class | Outer / inner class |
| `aa` / `ia` | Parameter | Outer / inner parameter (argument) |
| `ai` / `ii` | Conditional | Outer / inner conditional |
| `al` / `il` | Loop | Outer / inner loop |
| `]f` / `[f` | Function | Next / previous function start (`]F` / `[F`: end) |
| `]c` / `[c` | Class | Next / previous class start (`]C` / `[C`: end); next / previous change in a diff window |
| `]a` / `[a` | Parameter | Next / previous parameter (`]A` / `[A`: end); `:next` / `:previous` without a parser |
| `]o` / `[o` | Scope | Next / previous scope |
| `]i` / `[i` | Conditional | Next / previous conditional |

## Find (Telescope)

| Shortcut | Name | Description |
|----------|------|-------------|
| `<leader>ff` | Find Files | Fuzzy find files in the project |
| `<leader>fg` | Find Grep | Live grep across the project |
| `<leader>fw` | Find Word | Grep for the word under the cursor (or the selection) |
| `<leader>fR` | Resume | Reopen the last picker where you left it |
| `<leader>ft` | Find Tests | Tests (any language with a test adapter) for the function, method, type or interface under the cursor, directly or through up to 3 levels of helpers. `<CR>` debugs the test, `<C-r>` runs it (or all marked with `<Tab>`), `<C-o>` opens it |
| `<leader>fb` | Find Buffers | Fuzzy find open buffers |
| `<leader>fr` | Find Recent Files | Fuzzy find recently opened files |
| `<leader>fm` | Find Marks | Browse and jump to marks |
| `<leader>fz` | Find Spelling | Spelling suggestions for the word under the cursor |
| `<leader>fs` | Find Symbols | Symbols in the current file (LSP) |
| `<leader>fS` | Find Workspace Symbols | Symbols across the project (LSP) |
| `<leader>/` | Show Keymaps | Every labeled keymap, grouped into Navigation, Review, Test, Edit and Git for scrolling; type a category name to filter to it, `<CR>` runs a normal-mode mapping |
| `<C-t>` (in a picker) | Send to Trouble | Keep the results (or the selected ones) as a Trouble list |

## LSP

Most are Neovim's defaults; the lists open in Telescope.

| Shortcut | Name | Description |
|----------|------|-------------|
| `gd` | Goto Definition | Jump to where the symbol is defined |
| `grr` | References | List references to the symbol |
| `gri` | Implementation | Jump to the implementation |
| `grt` | Type Definition | Jump to the type definition |
| `<leader>ci` | Incoming Calls | Functions (and tests) that call this one |
| `<leader>co` | Outgoing Calls | Functions this one calls |
| `grn` | Rename | Rename the symbol across the project |
| `gra` | Code Action | Show code actions (fixes, organize imports) |
| `grx` | Run Codelens | Run the code lens on the current line |
| `K` | Hover | Show documentation for the symbol |
| `<C-s>` (insert) | Signature Help | Show the function signature |
| `]d` / `[d` | Diagnostic | Next / previous diagnostic |
| `<C-w>d` | Diagnostic Float | Show the diagnostic under the cursor |

## Completion (blink.cmp)

| Shortcut | Name | Description |
|----------|------|-------------|
| `<C-space>` | Show | Open completion, or its documentation |
| `<C-j>` / `<C-k>` | Select | Next / previous item |
| `<CR>` / `<C-y>` | Accept | Accept the selected item |
| `<C-e>` | Hide | Close the completion menu |
| `<Tab>` / `<S-Tab>` | Snippet Jump | Next / previous snippet placeholder |

## Git

| Shortcut | Name | Description |
|----------|------|-------------|
| `]h` / `[h` | Next / Prev Hunk | Jump to the next or previous change |
| `<leader>gs` | Stage Hunk | Stage the hunk (or selected lines) |
| `<leader>gr` | Reset Hunk | Discard the hunk (or selected lines) |
| `<leader>gp` | Preview Hunk | Preview the hunk in a popup |
| `<leader>gb` | Blame Line | Show git blame for the current line |
| `<leader>gd` | Diff This | Diff the file against the index |
| `<leader>gD` | Diff This ~ | Diff the file against the last commit |
| `<leader>gB` | Blame File | Full-file blame in a side window |
| `<leader>gm` | Signs vs Merge Base | Toggle signs (and `]h`/`[h`) between the index and the branch's merge base |
| `<leader>dv` | Diff View | Open a diff view of uncommitted changes |
| `<leader>dm` | Diff Branch | Review the branch: changes since its merge base, with LSP working on the right |
| `<leader>df` | Diff File History | Git history of the current file |
| `<leader>dh` | Diff Repo History | Git history of the repository |
| `<leader>dc` | Diff Close | Close the diff view |
| `]c` / `[c` (diff) | Next / Prev Change | Jump between changes in a diff |

## Diagnostics (Trouble)

| Shortcut | Name | Description |
|----------|------|-------------|
| `<leader>xx` | Diagnostics | Toggle project-wide diagnostics |
| `<leader>xX` | Buffer Diagnostics | Toggle diagnostics for the current buffer |
| `<leader>xs` | Symbols | Toggle the symbol outline |
| `<leader>xl` | LSP | Toggle LSP definitions and references |
| `<leader>xL` | Location List | Toggle the location list |
| `<leader>xQ` | Quickfix List | Toggle the quickfix list |

## Test and debug (Python, Go, TypeScript/JavaScript, Rust)

| Shortcut | Name | Description |
|----------|------|-------------|
| `<leader>tn` | Run Nearest | Run the nearest test |
| `<leader>tf` | Run File | Run the tests in the current file |
| `<leader>tT` | Run All | Run the whole test suite |
| `<leader>tc` | Run Tests for This | Run the tests for the symbol under the cursor (see `<leader>ft`) |
| `<leader>tl` | Run Last | Run the last test again |
| `<leader>td` | Debug Nearest | Debug the nearest test |
| `<leader>tw` | Watch | Rerun the file's tests on every save (toggle) |
| `<leader>tx` | Stop Test | Stop the running test |
| `<leader>ts` | Test Summary | Toggle the test summary |
| `<leader>to` | Test Output | Show the test output |
| `<leader>tO` | Output Panel | Toggle the panel with all test output |
| `]x` / `[x` | Failed Test | Jump to the next / previous failed test |
| `<leader>tu` | DAP UI | Toggle the debugger UI |
| `<F5>` | Continue | Start or continue debugging |
| `<F9>` | Toggle Breakpoint | Add or remove a breakpoint on the current line |
| `<F10>` | Step Over | Run the next line, skipping function internals |
| `<F11>` | Step Into | Step into the function on the current line |
| `<F12>` | Step Out | Step out of the current function |
| `<S-F5>` | Stop | Stop debugging |
| `<C-S-F5>` | Restart | Restart the debug session |
| `<leader>b` | Toggle Breakpoint | Same as `<F9>` |
| `<leader>B` | Conditional Breakpoint | Set a breakpoint with a condition |
