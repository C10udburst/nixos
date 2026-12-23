# Desktop worker: the driftwm stack (stevia variant); apps are cached by the
# dedicated apps worker instead.
_: {
  features = {
    shell.utils.llm.enable = false;

    core.hardware.touchscreen = true;

    gui = {
      apps.enable = false;
      desktop.driftwm = {
        enable = true;
        stevia = true;
      };
    };
  };
}
