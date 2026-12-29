# Apps worker: the rest of the apps suite; the browser (and its webapps and
# bundled extensions) is cached by the dedicated browser worker instead.
_: {
  features = {
    shell.utils.llm.enable = false;

    gui = {
      desktop.enable = false;
      apps = {
        browser.enable = false;
        threed.enable = false;
      };
    };
  };
}
