# Threed worker: the 3D suite (blender, freecad, openscad, orca); the rest of
# the apps, desktop and dev are cached by their own workers.
_: {
  features = {
    shell.utils.llm.enable = false;

    core.hardware = {
      nvidia = true;
    };

    gui = {
      enable = false;
      threed.enable = true;
    }
  };
}
