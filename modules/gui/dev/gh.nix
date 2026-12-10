{
  config,
  lib,
  pkgs,
  ...
}: let
  devEnabled = config.features.gui.dev.enable;
  cfg = config.features.gui.dev.gh;

  # agenix deploys the GitHub secret as a nix.conf snippet (modules/core/nix.nix).
  tokenFile = config.age.secrets.github-token.path or "/run/agenix/github-token";

  # Reduce the secret to a bare PAT: handles nix.conf `access-tokens =
  # github.com=<tok>`, `export GH_TOKEN=<tok>` and plain single-line tokens.
  extractToken = pkgs.writeShellScript "gh-token-extract" ''
    ${pkgs.gawk}/bin/awk '
      function clean(s) {
        sub(/^["\047]+/, "", s)
        sub(/[^A-Za-z0-9_.-].*$/, "", s)
        return s
      }
      {
        line = $0
        sub(/^[ \t\r]+/, "", line)
        if (line == "" || line ~ /^#/) next
        if (line ~ /github\.com=/) { sub(/.*github\.com=/, "", line); print clean(line); exit }
        sub(/^export[ \t]+/, "", line)
        if (line ~ /=/) {
          key = line
          sub(/=.*$/, "", key)
          if (key ~ /TOKEN/) { sub(/^[^=]*=[ \t]*/, "", line); print clean(line); exit }
          next
        }
        print clean(line); exit
      }
    ' "$1"
  '';

  # Injected into gh's wrapper: authenticate from agenix unless the caller
  # already supplied a token of its own.
  tokenSnippet = ''
    if [ -z "''${GH_TOKEN:-}" ] && [ -z "''${GITHUB_TOKEN:-}" ] && [ -r "${tokenFile}" ]; then
      gh_pat="$(${extractToken} "${tokenFile}")"
      if [ -n "$gh_pat" ]; then
        export GH_TOKEN="$gh_pat"
      fi
    fi
  '';

  # symlinkJoin keeps gh's completions and man pages while swapping in the wrapper.
  ghWrapped = pkgs.symlinkJoin {
    name = "gh-wrapped";
    paths = [pkgs.gh];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      rm $out/bin/gh
      makeWrapper ${lib.getExe pkgs.gh} $out/bin/gh --run ${lib.escapeShellArg tokenSnippet}
    '';
  };
in {
  options.features.gui.dev.gh = lib.mkOption {
    type = lib.types.bool;
    default = devEnabled && true;
  };

  config = lib.mkIf cfg {
    environment.systemPackages = [ghWrapped];
  };
}
