# The tests in ../tests, as derivations. Each one runs a spec inside the
# packaged Neovim (full config, plenary's busted) in the Nix sandbox: no
# network, a fresh home, and only the programs listed here on PATH.
{
  lib,
  pkgs,
  nvim,
  executables,
}:

let
  tests = ../tests;
  fixtures = ../tests/fixtures;

  # Run `spec` (a path under tests/). With `fixture`, the run happens in a
  # writable copy of that project; `path` is the toolchain on PATH.
  runSpec =
    {
      name,
      spec,
      fixture ? null,
      path ? [ ],
      setup ? "",
    }:
    pkgs.runCommand "andrew-neovim-test-${name}" { } ''
      set -o pipefail
      export HOME=$TMPDIR/home
      export XDG_CONFIG_HOME=$TMPDIR/config XDG_DATA_HOME=$TMPDIR/data
      export XDG_STATE_HOME=$TMPDIR/state XDG_CACHE_HOME=$TMPDIR/cache
      mkdir -p $HOME $XDG_CONFIG_HOME $XDG_DATA_HOME $XDG_STATE_HOME $XDG_CACHE_HOME
      export PATH=${lib.makeBinPath ([ pkgs.coreutils ] ++ path)}
      export ANDREW_EXECUTABLES=${lib.concatStringsSep "," executables}

      cd $TMPDIR
      ${lib.optionalString (fixture != null) ''
        cp -r ${fixture} work
        chmod -R u+w work
        cd work
      ''}
      ${setup}

      # plenary exits Neovim with the result; an error before it takes over
      # would leave the headless Neovim running, so exit with a failure then
      ${lib.getExe nvim} --headless \
        -c "lua package.path = '${tests}/?.lua;' .. package.path" \
        -c "lua local ok, err = pcall(function() require('plenary.busted').run('${tests}/${spec}') end)
            if not ok then io.stderr:write(tostring(err), '\n'); vim.cmd('cquit 1') end" \
        2>&1 | tee $TMPDIR/log
      touch $out
    '';

  python = pkgs.python3.withPackages (ps: [ ps.pytest ]);
  nodeModules = pkgs.importNpmLock.buildNodeModules {
    npmRoot = fixtures + "/typescript";
    inherit (pkgs) nodejs;
  };
in
{
  # Fast: no toolchains, part of `nix flake check`
  spec = lib.genAttrs [ "startup" "keymaps" "compat" ] (
    name:
    runSpec {
      inherit name;
      spec = "spec/${name}_spec.lua";
    }
  );

  # The review workflow per language, against the fixture projects: find
  # the tests for a function, run them, debug one to a breakpoint
  integration = {
    python = runSpec {
      name = "python";
      spec = "integration/python_spec.lua";
      fixture = fixtures + "/python";
      path = [ python ];
    };

    go = runSpec {
      name = "go";
      spec = "integration/go_spec.lua";
      fixture = fixtures + "/go";
      path = [ pkgs.go ];
      setup = ''
        export GOPATH=$TMPDIR/go GOCACHE=$TMPDIR/go-cache GOTOOLCHAIN=local GOPROXY=off
      '';
    };

    typescript = runSpec {
      name = "typescript";
      spec = "integration/typescript_spec.lua";
      fixture = fixtures + "/typescript";
      path = [ pkgs.nodejs ];
      # A writable copy: vitest writes its cache into node_modules
      setup = ''
        cp -r ${nodeModules}/node_modules node_modules
        chmod -R u+w node_modules
      '';
    };

    rust = runSpec {
      name = "rust";
      spec = "integration/rust_spec.lua";
      fixture = fixtures + "/rust";
      path = [
        pkgs.cargo
        pkgs.rustc
        pkgs.stdenv.cc # the linker
      ];
      setup = ''
        export CARGO_HOME=$TMPDIR/cargo CARGO_NET_OFFLINE=true
        export RUST_SRC_PATH=${pkgs.rustPlatform.rustLibSrc}
      '';
    };
  };
}
