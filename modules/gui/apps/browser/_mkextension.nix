# Build an unpacked Chromium extension from source.
#
# The extension directory lands in $out/<pname>/ (pname is unique per
# extension), so several extensions can coexist in one buildEnv profile
# without colliding on shared top-level files like manifest.json.
#
# pkgManager:
#   "npm"  → buildNpmPackage (depsHash = npmDepsHash)
#   "pnpm" → fetchPnpmDeps + pnpmConfigHook (depsHash = pnpmDepsHash)
#   null   → hand-rolled buildPhase (no package manager hook)
#
# extensionKey injects a fixed public key into manifest.json so the
# extension ID is stable across rebuilds (needed for toolbar pinning).
{
  lib,
  pkgs,
}: {
  pname,
  # Derived from the source tree when omitted (see versionFile/versionFrom).
  version ? null,
  versionFile ? "package.json",
  versionFrom ? null,
  # Used when the version file has no "version" key (some upstreams
  # never publish one in package.json).
  versionFallback ? "unstable",
  # Browser extensions are pure JS; lifecycle scripts only phone home
  # (chromedriver/chrome-for-testing downloads). Apply to ci and rebuild.
  npmInstallFlags ? ["--ignore-scripts"],
  # Extra flags for every npm command (e.g. --legacy-peer-deps for the
  # arborist peer-resolution storm on huge workspace monorepos).
  npmFlags ? [],
  src,
  pkgManager ? "npm",
  depsHash ? null,
  buildScript ? "build",
  buildPhase ? null,
  outDir ? ".",
  extensionKey ? null,
  postPatch ? "",
  nativeBuildInputs ? [],
}: let
  # Read the version straight out of the pinned source so it can never
  # drift from the flake input: JSON files yield their top-level "version"
  # (the first such key is always the package's own), plain files (e.g.
  # uBlock's dist/version) yield their trimmed contents.
  autoVersion = let
    contents = builtins.readFile "${
      if versionFrom == null
      then src
      else versionFrom
    }/${versionFile}";
    ifJson = lib.hasSuffix ".json" versionFile;
    parts = builtins.split ''"version"[[:space:]]*:[[:space:]]*"([^"]+)"'' contents;
  in
    if !ifJson
    then lib.removeSuffix "\n" contents
    else if builtins.length parts < 3
    then versionFallback
    else let
      cap = builtins.elemAt parts 1;
    in
      if builtins.isList cap
      then builtins.head cap
      else cap;
  effectiveVersion =
    if version != null
    then version
    else autoVersion;

  installExtension = ''
    runHook preInstall
    mkdir -p $out/${pname}
    cp -R ${outDir}/. $out/${pname}/
    ${lib.optionalString (extensionKey != null) ''
      ${pkgs.jq}/bin/jq '.key = "${extensionKey}"' \
        $out/${pname}/manifest.json > $out/${pname}/manifest.json.tmp \
        && mv $out/${pname}/manifest.json.tmp $out/${pname}/manifest.json
    ''}
    runHook postInstall
  '';

  runScript = cmd: ''
    runHook preBuild
    ${cmd}
    runHook postBuild
  '';

  npmDrv = pkgs.buildNpmPackage {
    inherit pname src;
    version = effectiveVersion;
    npmDepsHash = depsHash;
    # The v1 cache misses entries that v3 workspace lockfiles need.
    npmDepsFetcherVersion = 2;
    npmRebuildFlags = npmInstallFlags;
    inherit npmFlags;
    inherit postPatch npmInstallFlags;
    nativeBuildInputs = nativeBuildInputs;
    buildPhase =
      if buildPhase != null
      then buildPhase
      else runScript "npm run ${buildScript}";
    installPhase = installExtension;
  };

  pnpmDrv = pkgs.stdenv.mkDerivation {
    inherit pname src;
    version = effectiveVersion;
    inherit postPatch;
    nativeBuildInputs =
      [
        pkgs.nodejs
        pkgs.pnpm
        pkgs.pnpmConfigHook
      ]
      ++ nativeBuildInputs;
    pnpmDeps = pkgs.fetchPnpmDeps {
      inherit pname src;
      version = effectiveVersion;
      pnpm = pkgs.pnpm;
      fetcherVersion = 4;
      hash = depsHash;
    };
    buildPhase =
      if buildPhase != null
      then buildPhase
      else runScript "pnpm run ${buildScript}";
    installPhase = installExtension;
  };

  rawDrv = pkgs.stdenv.mkDerivation {
    inherit pname src;
    version = effectiveVersion;
    inherit postPatch;
    nativeBuildInputs = nativeBuildInputs;
    buildPhase = buildPhase;
    installPhase = installExtension;
  };
in
  if pkgManager == "npm"
  then npmDrv
  else if pkgManager == "pnpm"
  then pnpmDrv
  else rawDrv
