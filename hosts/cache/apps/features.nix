# Apps worker: browser webapps only; desktop and dev toolchains are cached by
# their own workers.
_: {
  features = {
    shell.utils.llm.enable = false;

    gui = {
      desktop.enable = false;
      apps.brave.apps = {
        office = true;
        social = {
          discord = true;
          telegram = true;
        };
      };
    };
  };
}
