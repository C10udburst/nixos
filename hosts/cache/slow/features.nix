# Slow worker: the SSE4.2 baseline (no AVX/AVX2) variants of everything the
# core.hardware.avx flag gates — voxtype (RUSTFLAGS x86-64-v2) and the pi
# coding agents (node instead of bun). Everything else is switched off.
_: {
  features = {
    core.hardware.avx = false;

    shell.utils.llm = {
      enable = true;
      antigravity = false;
      mini.enable = false;
      omp.enable = false;
      pi = {
        enable = true;
        organizeer = true;
      };
    };

    gui = {
      desktop.enable = false;
      # voxtype lives under gui.services; the explicit enable beats the gate
      # on gui.enable, same trick as the threed worker's apps.threed.
      services = {
        enable = true;
        voxtype.enable = true;
      };
      apps.enable = false;
    };
  };
}
