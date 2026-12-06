# Server worker: the web stack plus the pi web/dash agents. Unlike the other
# workers this one keeps shell.utils.llm on, since pi.web lives under it.
_: {
  features = {
    gui.enable = false;

    server = {
      enable = true;
      web.enable = true;
    };

    shell.utils.llm.pi.web = {
      enable = true;
      dash.enable = true;
    };
  };
}
