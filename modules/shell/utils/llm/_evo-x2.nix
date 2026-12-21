let
  baseUrl = "https://evo-x2.brix0.wilkins.pl.eu.org/v1";

  # Thinking levels in increasing order; "off" is a pi-only key.
  levels = [
    "minimal"
    "low"
    "medium"
    "high"
    "xhigh"
    "max"
  ];

  supported = m: l: m.effortMap.${l} or null != null;

  # Normalize thinkingFormat for OMP where Pi-specific formats like "deepseek"
  # don't have a direct 1:1 value in models.yml.
  toOmpThinkingFormat = fmt:
    if fmt == "deepseek"
    then "openai"
    else fmt;

  # Build per-model `compat` if `thinkingFormat` or `m.compat` is present.
  mkCompat = m: mapFormat: let
    baseCompat = m.compat or {};
    fmtAttr =
      if m ? thinkingFormat && m.thinkingFormat != null
      then {thinkingFormat = mapFormat m.thinkingFormat;}
      else {};
    merged = baseCompat // fmtAttr;
  in
    if merged == {}
    then {}
    else {compat = merged;};

  # omp: thinking.efforts is the ordered non-null levels and thinking.effortMap
  # is emitted only when a level maps to a differently named provider value.
  toOmpModel = m:
    {
      inherit
        (m)
        id
        name
        contextWindow
        maxTokens
        ;
    }
    // (
      if m ? input
      then {inherit (m) input;}
      else {}
    )
    // (mkCompat m toOmpThinkingFormat)
    // (
      if m ? effortMap
      then let
        efforts = builtins.filter (l: supported m l) levels;
        remapped = builtins.filter (l: supported m l && m.effortMap.${l} != l) levels;
      in {
        reasoning = true;
        thinking =
          {
            mode = "effort";
            inherit efforts;
          }
          // (
            if remapped == []
            then {}
            else {
              effortMap = builtins.listToAttrs (
                map (l: {
                  name = l;
                  value = m.effortMap.${l};
                })
                remapped
              );
            }
          );
      }
      else {}
    );

  # pi: thinkingLevelMap is the effortMap verbatim; nulls mark unsupported levels.
  toPiModel = m:
    {
      inherit
        (m)
        id
        name
        contextWindow
        maxTokens
        ;
    }
    // (
      if m ? input
      then {inherit (m) input;}
      else {}
    )
    // (mkCompat m (fmt: fmt))
    // (
      if m ? effortMap
      then {
        reasoning = true;
        thinkingLevelMap = m.effortMap;
      }
      else {}
    );

  models = [
    {
      id = "deepseek-v4.1-1214";
      name = "DeepSeek V4.1 Flash 1214 768B (osmos-evo-s + Q5_K dense overlay) with DSpark drafting, 1M context";
      contextWindow = 1048576;
      maxTokens = 32768;
      thinkingFormat = "deepseek";
      # libosmos DS dialect: minimal/low -> 50, medium/high -> 75, xhigh/max -> 100;
      # "none" (or thinking: {type: "disabled"}) switches thinking off.
      effortMap = {
        off = "none";
        minimal = "minimal";
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "xhigh";
        max = "max";
      };
    }
    {
      id = "deepseek-v4.1-flash";
      name = "DeepSeek V4.1 Flash UD-IQ1_M (140 GB + 203 GB streamed Engram table) with DSpark drafting, 1M context";
      contextWindow = 1048576;
      maxTokens = 32768;
      thinkingFormat = "deepseek";
      effortMap = {
        off = "none";
        minimal = "minimal";
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "xhigh";
        max = "max";
      };
    }
    {
      id = "deepseek-v4.1-flash-uncensored";
      name = "DeepSeek V4.1 Flash UD-IQ1_M Uncensored (runtime abliteration overlay, shared weights)";
      contextWindow = 1048576;
      maxTokens = 32768;
      thinkingFormat = "deepseek";
      effortMap = {
        off = "none";
        minimal = "minimal";
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "xhigh";
        max = "max";
      };
    }
    {
      id = "gemma4-it:e2b";
      name = "Gemma 4 IT e2b on the Ryzen AI NPU via OpenFlowLM";
      contextWindow = 32768;
      maxTokens = 8192;
    }
    {
      id = "glm-5.3-flash";
      name = "GLM-5.3-Flash EXL3 (320B total, 18B active) with MTP speculative decoding & vision";
      contextWindow = 524288;
      maxTokens = 32768;
      input = [
        "text"
        "image"
      ];
      thinkingFormat = "zai";
      # Kyojin's GLM template takes low/medium/high/max (default medium); no off, no minimal.
      effortMap = {
        off = null;
        minimal = null;
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "max";
        max = "max";
      };
    }
    {
      id = "glm-5.3-flash-uncensored";
      name = "GLM-5.3-Flash EXL3 Uncensored (320B, runtime refusal-direction ablit hook)";
      contextWindow = 524288;
      maxTokens = 32768;
      input = [
        "text"
        "image"
      ];
      thinkingFormat = "zai";
      effortMap = {
        off = null;
        minimal = null;
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "max";
        max = "max";
      };
    }
    {
      id = "muse-glimmer-1.5";
      name = "Muse-Glimmer-1.5-30B (Meta INT4-QAT, W4A8) with DFlash2 drafter & vision";
      contextWindow = 1048576;
      maxTokens = 32768;
      input = [
        "text"
        "image"
      ];
      thinkingFormat = "openai";
      # Harmony ATEM takes only low/medium/high/xhigh (default xhigh); "none" and "max" are refused.
      effortMap = {
        off = null;
        minimal = null;
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "xhigh";
        max = null;
      };
    }
    {
      id = "nemochonk-nano";
      name = "NemoChonk Nano 95B-A7B UD-Q4_K_XL with MTP speculative decoding & vision";
      contextWindow = 1048576;
      maxTokens = 32768;
      input = [
        "text"
        "image"
      ];
      thinkingFormat = "openai";
      # Gufo maps minimal/low -> low, medium/high -> high, xhigh/max -> max, off -> low.
      effortMap = {
        off = "none";
        minimal = "minimal";
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "xhigh";
        max = "max";
      };
    }
    {
      id = "qwen3:8b";
      name = "Qwen 3 8B on the Ryzen AI NPU via OpenFlowLM";
      contextWindow = 32768;
      maxTokens = 8192;
    }
    {
      id = "qwen3.8-flash-next";
      name = "Qwen 3.8 Flash Next UD-Q4_K_XL with MTP speculative decoding & vision";
      contextWindow = 262144;
      maxTokens = 32768;
      input = [
        "text"
        "image"
      ];
      # Gufo validates the full ladder and maps per model (qwen4: minimal -> low,
      # medium -> high, higher -> xhigh); "none" switches thinking off.
      thinkingFormat = "openai";
      effortMap = {
        off = "none";
        minimal = "minimal";
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "xhigh";
        max = "max";
      };
    }
    {
      id = "qwen3.8-flash-next-uncensored";
      name = "Qwen 3.8 Flash Next Uncensored Q4 Mix with MTP speculative decoding & vision";
      contextWindow = 262144;
      maxTokens = 32768;
      input = [
        "text"
        "image"
      ];
      thinkingFormat = "openai";
      effortMap = {
        off = "none";
        minimal = "minimal";
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "xhigh";
        max = "max";
      };
    }
    {
      id = "qwen4-35b-a3b";
      name = "Qwen4 35B-A3B UD-Q4_K_XL with built-in MTP speculative decoding & vision";
      contextWindow = 524288;
      maxTokens = 32768;
      input = [
        "text"
        "image"
      ];
      thinkingFormat = "openai";
      effortMap = {
        off = "none";
        minimal = "minimal";
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "xhigh";
        max = "max";
      };
    }
    {
      id = "qwen4-35b-a3b-uncensored";
      name = "Qwen4 35B-A3B Abliterated UD-Q4_K_XL with built-in MTP speculative decoding & vision";
      contextWindow = 524288;
      maxTokens = 32768;
      input = [
        "text"
        "image"
      ];
      thinkingFormat = "openai";
      effortMap = {
        off = "none";
        minimal = "minimal";
        low = "low";
        medium = "medium";
        high = "high";
        xhigh = "xhigh";
        max = "max";
      };
    }
    {
      id = "ripple-65b";
      name = "Ripple-65B Preview AD-Q6_K - dense 65B agentic coder (SWA + NoPE, recursive arch)";
      contextWindow = 262144;
      maxTokens = 16384;
    }
  ];
in {
  inherit baseUrl models;

  # Full ~/.pi/agent/models.json document for the "llm" provider.
  piJson = builtins.toJSON {
    providers.llm = {
      api = "openai-completions";
      apiKey = "none";
      baseUrl = baseUrl;
      compat = {
        supportsDeveloperRole = false;
        supportsReasoningEffort = true;
      };
      models = map toPiModel models;
      name = "EVO-X2 LLM Gateway (llm:8080)";
    };
  };

  # Attribute set for the "llm" provider, rendered with pkgs.formats.yaml into
  # ~/.omp/agent/models.yml.
  ompRegistry = {
    providers.llm = {
      api = "openai-completions";
      # Gateway is unauthenticated; `auth: none` waives the apiKey requirement.
      auth = "none";
      baseUrl = baseUrl;
      compat = {
        supportsDeveloperRole = false;
        supportsReasoningEffort = true;
      };
      models = map toOmpModel models;
    };
  };
}
