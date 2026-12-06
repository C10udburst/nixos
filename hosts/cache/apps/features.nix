# Apps worker: browser webapps and the rest of the apps suite; threed, desktop
# and dev toolchains are cached by their own workers.
_: {
  features = {
    shell.utils.llm.enable = false;

    gui = {
      desktop.enable = false;
      apps = {
        threed.enable = false;
        brave.apps = {
          office = true;
          social = {
            discord = true;
            telegram = true;
          };
        };
      };
    };
  };
}
