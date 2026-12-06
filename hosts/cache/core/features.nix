# Bare-minimum baseline every device inherits: canonical core/services/shell
# defaults with the domain features (gui, server) and llm tooling off.
_: {
  features = {
    gui.enable = false;
    shell.utils.llm.enable = false;
  };
}
