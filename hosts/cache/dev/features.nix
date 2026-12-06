# Dev worker: development toolchains (arduino, android) plus the llm tooling
# dev hosts use; apps and desktop are cached by their own workers.
_: {
  features = {
    shell.utils.llm.enable = true;

    gui = {
      apps.enable = false;
      desktop.enable = false;
      dev = {
        enable = true;
        documents.enable = false;
        arduino.enable = true;
        android = {
          dev = true;
          jadx = true;
        };
        programming = {
          go = false;
          kotlin = false;
          rust = false;
          node = false;
        };
      };
    };
  };
}
