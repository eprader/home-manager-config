{ config, lib, pkgs, ... }:

let
  cfg = config.programs.dagger;
  inherit (lib) mkEnableOption mkIf mkOption optional types;

  # dagger is not packaged in nixpkgs, and this host's Nix builds run in a
  # networkless sandbox, so it cannot be built from source with buildGoPackage
  # (that would need a precomputed vendorSha256 for every Go module). We package
  # the official prebuilt binary from the v1.0.0 release instead.
  # shortcut: engineVersion below retags only the engine image; to upgrade the
  # CLI, bump cliVersion and sha256 together.
  cliVersion = "1.0.0";
  dagger = pkgs.runCommand "dagger-${cliVersion}" {
    nativeBuildInputs = [ pkgs.coreutils ];
  } ''
    mkdir -p $out/bin
    cp ${pkgs.fetchzip {
      url = "https://github.com/dagger/dagger/releases/download/v${cliVersion}/dagger_v${cliVersion}_linux_amd64.tar.gz";
      sha256 = "0gpxj7knadsgqs47x118iq6x838j6fi60schyhi922zcrip775p0";
      stripRoot = false;
    }}/dagger $out/bin/dagger
    chmod +x $out/bin/dagger
  '';

  # e.g. image+docker://registry.dagger.io/engine:v1.0.0
  engineUrl =
    if cfg.engineUrl != null then cfg.engineUrl
    else "image+${cfg.engine}://registry.dagger.io/engine:v${cfg.engineVersion}";

  # Wrapper that forwards --engine so every invocation reuses the same engine
  # (and its content-store cache) instead of a fresh ephemeral engine per call.
  daggerWithEngine = pkgs.writeShellScriptBin "dagger" ''
    exec ${dagger}/bin/dagger --engine "${engineUrl}" "$@"
  '';

  # apple/finch/kiri/kubectl are not in nixpkgs: install them manually.
  runtime =
    if cfg.engineUrl != null then null
    else if cfg.engine == "podman" then pkgs.podman
    else if cfg.engine == "nerdctl" then pkgs.nerdctl
    else null;
in
{
  options.programs.dagger = {
    enable = mkEnableOption "dagger";

    engine = mkOption {
      type = types.enum [ "docker" "podman" "apple" "finch" "nerdctl" "kiri" "kubectl" ];
      default = "docker";
      description = ''
        Runtime used to start the Dagger engine image, composed as
        `image+<engine>://registry.dagger.io/engine:v<engineVersion>`.

        A persistent engine keeps Dagger's content-store cache across runs
        (~2s warm vs ~1m17s cold to pull images and install tools).

        podman/nerdctl are installed automatically (they are in nixpkgs);
        apple/finch/kiri/kubectl must be installed manually.
        Ignored when `engineUrl` is set.
      '';
    };

    engineVersion = mkOption {
      type = types.str;
      default = "1.0.0";
      description = "Dagger engine image version, without leading `v` (e.g. `1.0.0` -> `registry.dagger.io/engine:v1.0.0`). Ignored when `engineUrl` is set.";
    };

    engineUrl = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = ''
        Full `--engine` value, overriding `engine`/`engineVersion` composition.
        Use for anything else from `dagger help engine`, e.g.
        `container://dagger-engine-v1.0.0`, `tcp://HOST:PORT`,
        `tls://HOST[:PORT]`, `ssh://[USER@]HOST[:PORT]`, `unix://PATH`,
        `kube-pod://POD`, `cloud`, or a bare `image://[IMAGE]`.
        When set, runtime packages are not auto-installed.
      '';
    };
  };

  config = mkIf cfg.enable {
    home.packages = [ daggerWithEngine ] ++ optional (runtime != null) runtime;

    # minFreeSpace overrides the engine's 20%-of-disk default GC target; on a
    # nearly full disk that prunes the whole cache at every session close.
    xdg.configFile."dagger/engine.json".text = builtins.toJSON {
      registries."docker.io".mirrors = [ "mirror.gcr.io" ];
      gc.minFreeSpace = "2GB";
    };
  };
}
