{
  config,
  lib,
  inputs,
  ...
}: let
  cfg = config.features.shell.utils.llm.pi.extensions;

  # The extension sources. Fixed locations, not options: they live next to this
  # module and only ever move with it. The `_` prefix keeps them out of
  # import-tree's module discovery, the `.ts` suffix keeps them out of Nix.
  litellm = ./_litellm.ts;
  googleSearch = ./_google-search.ts;
  queue = ./_queue.ts;
  # A pi package directory: pi resolves its package.json `pi.extensions`
  # manifest, so the repo root is the extension path.
  contextView = inputs.pi-context-view;

  # Substring a model's baseUrl must contain for the lease logic to arm itself;
  # models served from anywhere else run ungated. Also fixed: it names the
  # gateway host rather than a deployment choice.
  gatewayDomain = "evo-x2.brix0.wilkins.pl.eu.org";
in {
  config.flake-file.inputs = {
    pi-context-view = {
      url = "github:dimk90/pi-context-view";
      flake = false;
    };
  };

  # Values shared with consumers that need one source or the gateway name on its
  # own: omp deploys files into its auto-discovery root rather than taking a
  # group wholesale, and it exports EVO_X2_QUEUE_DOMAIN straight from the module.
  # Internal options with no default, so they stay out of the host-facing
  # feature tree entirely.
  options.features.shell.utils.llm.pi.extensions.shared = {
    gatewayDomain = lib.mkOption {
      type = lib.types.str;
      internal = true;
    };
    googleSearch = lib.mkOption {
      type = lib.types.path;
      internal = true;
    };
    # ─────────────────────────────────────────────────────────────────────
    # Extension groups shared by every pi-family agent.
    #
    #   baseExtensions     the /enqueue machine lease; loaded by pi and omp.
    #   piExtensions       base + the LiteLLM catalog; loaded by the full pi agent
    #                      and the organizer pi.
    #   piAgentExtensions  pi + the web search tool + the context viewer; loaded
    #                      by the terminal pi and pi-web.
    #
    # The prompt is not in any group: every pi agent takes it from SYSTEM.md in
    # its own agent directory, see the llm/pi/prompt/default.nix module.
    #
    # omp takes `baseExtensions` plus the search tool from `shared`.
    # ─────────────────────────────────────────────────────────────────────
    baseExtensions = lib.mkOption {
      type = lib.types.listOf lib.types.path;
      internal = true;
    };
    piExtensions = lib.mkOption {
      type = lib.types.listOf lib.types.path;
      internal = true;
    };
    piAgentExtensions = lib.mkOption {
      type = lib.types.listOf lib.types.path;
      internal = true;
    };
  };

  options.features.shell.utils.llm.pi.extensions = {
    # Base URLs of the external gateways; a null URL leaves the matching
    # extension out of every agent that loads the group.
    litellmUrl = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "https://llm.brix0.wilkins.pl.eu.org";
    };

    # A googleaisearch2api gateway, suspended behind Sablier and woken on demand.
    googleUrl = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "https://google-ai-proxy.brix0.wilkins.pl.eu.org";
    };

    # The EVO-X2 host serving /api/reservations, which the /enqueue lease uses.
    reservationsUrl = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "https://evo-x2.brix0.wilkins.pl.eu.org";
    };

    # The gateway URLs the deployed extensions read; every consumer exports the
    # part of this it actually loads.
    environment = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = lib.filterAttrs (_: value: value != null) {
        LITELLM_API_BASE = cfg.litellmUrl;
        GOOGLE_SEARCH_API_BASE = cfg.googleUrl;
        EVO_X2_RESERVATIONS_URL = cfg.reservationsUrl;
        EVO_X2_QUEUE_DOMAIN =
          if cfg.reservationsUrl != null
          then gatewayDomain
          else null;
      };
    };
  };

  config.features.shell.utils.llm.pi.extensions.shared = let
    base = lib.optional (cfg.reservationsUrl != null) queue;
    pi = base ++ lib.optional (cfg.litellmUrl != null) litellm;
  in {
    inherit gatewayDomain googleSearch;
    baseExtensions = base;
    piExtensions = pi;
    piAgentExtensions =
      pi
      ++ lib.optional (cfg.googleUrl != null) googleSearch
      ++ [contextView];
  };
}
