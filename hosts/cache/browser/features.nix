# Browser worker: ungoogled-chromium with its bundled extensions and the
# browser webapps; every other domain is switched off to keep the closure
# small.
_: {
  features = {
    shell.utils.llm.enable = false;

    gui = {
      desktop.enable = false;
      apps = {
        editors.enable = false;
        social.enable = false;
        threed.enable = false;
        tools.enable = false;
        viewers.enable = false;
        browser = {
          enable = true;
          apps = {
            office = true;
            social = {
              discord = true;
              telegram = true;
            };
          };
        };
      };
    };
  };
}
