{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.features.shell.scripts.documents;

  # EVO-X2 gateway, taken from the shared llm catalog (the single source of truth)
  gatewayUrl = lib.removeSuffix "/v1" (import ../../utils/llm/_evo-x2.nix).baseUrl;

  glmocr = pkgs.python3Packages.buildPythonApplication {
    pname = "glmocr";
    version = "unstable";
    format = "pyproject";

    src = inputs.glmocr-src;

    # Self-hosted mode against the gateway instead of Zhipu cloud (MaaS); api_port
    # follows api_url so the socket preflight reaches 443, and the tunnel serves a
    # public cert so TLS verification stays on.
    postPatch = ''
      substituteInPlace glmocr/config.yaml \
        --replace-fail 'enabled: true # Set to true to use MaaS mode' 'enabled: false # Disabled: self-hosted mode' \
        --replace-fail 'api_port: 8080' 'api_port: 443' \
        --replace-fail 'api_url: null # full URL override (optional)' 'api_url: ${gatewayUrl}/v1/chat/completions # EVO-X2 gateway' \
        --replace-fail 'verify_ssl: false' 'verify_ssl: true'
    '';

    build-system = with pkgs.python3Packages; [
      setuptools
      wheel
    ];

    dependencies = with pkgs.python3Packages; [
      pillow
      numpy
      requests
      pydantic
      pyyaml
      portalocker
      python-dotenv
      tqdm
      pymupdf
      opencv4
      torch
      torchvision
      transformers
      sentencepiece
      accelerate
      pypdfium2
    ];

    doCheck = false;
  };
in {
  config = lib.mkMerge [
    {
      flake-file.inputs = {
        glmocr-src = {
          url = "github:zai-org/GLM-OCR";
          flake = false;
        };
      };
    }
    (lib.mkIf cfg {
      environment.systemPackages = [
        glmocr
      ];
    })
  ];
}
