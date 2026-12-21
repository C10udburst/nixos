# Server worker: the web stack plus the pi web/dash agents. shell is off; the
# explicit pi.web enable below overrides the gate, same trick as other workers.
_: {
  features = {
    gui.enable = false;
    shell.enable = false;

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
