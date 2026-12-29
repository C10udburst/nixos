# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  description = "NixOS Dendritic Configuration";

  outputs = inputs: import ./outputs.nix inputs;

  inputs = {
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    curveswb = {
      url = "github:tomate44/CurvesWB";
      flake = false;
    };
    driftwm = {
      url = "github:malbiruk/driftwm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    driftwm-desktop = {
      url = "github:C10udburst/driftwm-desktop";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    extension-bw-lite = {
      url = "github:yowmamasita/bw-lite";
      flake = false;
    };
    extension-consent-o-matic = {
      url = "github:cavi-au/consent-o-matic";
      flake = false;
    };
    extension-dearrow = {
      url = "github:ajayyy/DeArrow";
      flake = false;
    };
    extension-fastforward = {
      url = "github:fastforwardteam/fastforward";
      flake = false;
    };
    extension-locales = {
      url = "github:ajayyy/ExtensionTranslations";
      flake = false;
    };
    extension-maze-utils = {
      url = "github:ajayyy/maze-utils";
      flake = false;
    };
    extension-opfs-explorer = {
      url = "github:hasanbayatme/opfs-explorer";
      flake = false;
    };
    extension-refined-github = {
      url = "github:refined-github/refined-github";
      flake = false;
    };
    extension-sponsorblock = {
      url = "github:ajayyy/SponsorBlock";
      flake = false;
    };
    extension-thingport = {
      url = "github:Thingport/Thingport";
      flake = false;
    };
    extension-uassets = {
      url = "github:uBlockOrigin/uAssets";
      flake = false;
    };
    extension-uassets-prod = {
      url = "github:uBlockOrigin/uAssets/gh-pages";
      flake = false;
    };
    extension-ublock = {
      url = "github:gorhill/ublock";
      flake = false;
    };
    extension-violentmonkey = {
      url = "github:violentmonkey/violentmonkey";
      flake = false;
    };
    fetlife-browser = {
      url = "git+ssh://git@github.com/C10udburst/fetlife-browser.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-file.url = "github:vic/flake-file";
    freecad-searchbar = {
      url = "github:APEbbers/SearchBar";
      flake = false;
    };
    gitr = {
      url = "https://github.com/islandspan-solutions/gitr/releases/latest/download/gitr-x86_64.AppImage";
      flake = false;
    };
    glmocr-src = {
      url = "github:zai-org/GLM-OCR";
      flake = false;
    };
    handwriting-input = {
      url = "github:C10udburst/handwriting-input";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    import-tree.url = "github:denful/import-tree";
    jetbra-netfilter = {
      url = "https://ipfs.filebase.io/ipns/3.jetbra.in/files/jetbra-8f6785eac5e6e7e8b20e6174dd28bb19d8da7550.zip";
      flake = false;
    };
    kimsay = {
      url = "github:IcaroJam/kimsay";
      flake = false;
    };
    material-osc = {
      url = "github:brahmkshatriya/material-osc";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mini-swe-agent-src = {
      url = "github:swe-agent/mini-swe-agent";
      flake = false;
    };
    nix-alien = {
      url = "github:thiagokokada/nix-alien";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcache-oci = {
      url = "github:cmspam/nixcache-oci";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixscope = {
      url = "git+ssh://git@github.com/C10udburst/nixscope.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia-cloudburst = {
      url = "github:C10udburst/noctalia-v5";
      flake = false;
    };
    noctalia-community-plugins = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    oci-lock = {
      url = "github:C10udburst/oci-lock";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    omp = {
      url = "github:can1357/oh-my-pi";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    openscad-bosl2 = {
      url = "github:BelfrySCAD/BOSL2";
      flake = false;
    };
    openscad-constructive = {
      url = "git+https://codeberg.org/solidboredom/constructive";
      flake = false;
    };
    openscad-obiscad = {
      url = "github:Obijuan/obiscad?dir=obiscad";
      flake = false;
    };
    openscad-round-anything = {
      url = "github:Irev-Dev/Round-Anything";
      flake = false;
    };
    organizeer.url = "git+ssh://git@github.com/C10udburst/Organizeer.git";
    pi = {
      url = "github:lukasl-dev/pi.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pi-context-view = {
      url = "github:dimk90/pi-context-view";
      flake = false;
    };
    pi-dashboard = {
      url = "github:C10udburst/pi-dashboard";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pi-web = {
      url = "github:agegr/pi-web";
      flake = false;
    };
    pimpmyfreecad = {
      url = "github:sedatkrn/PimpMyFreeCAD";
      flake = false;
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        home-manager.follows = "home-manager";
        nixpkgs.follows = "nixpkgs";
      };
    };
    ranger-archives = {
      url = "github:maximtrp/ranger-archives";
      flake = false;
    };
    ranger-devicons = {
      url = "github:alexanderjeurissen/ranger_devicons";
      flake = false;
    };
    rclone-flake = {
      url = "github:C10udburst/rclone-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rusty-teams = {
      url = "github:danieldaeschle/rusty-teams";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    scrcpy-app = {
      url = "github:C10udburst/scrcpy-app";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    silentsddm = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    simplecad = {
      url = "github:igsova/SimpleCAD";
      flake = false;
    };
    stylix = {
      url = "github:nix-community/stylix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    webicons = {
      url = "github:C10udburst/webicons-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
