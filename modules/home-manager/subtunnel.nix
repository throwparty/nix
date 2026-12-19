{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf mkOption types;
  cfg = config.programs.subtunnel;

  wrapper = pkgs.writeShellApplication {
    name = "subtunnel";
    text = ''
      if [[ "''${1-}" == local ]]; then
        has_help=0
        has_to=0
        has_token=0
        for arg in "''${@:2}"; do
          case "$arg" in
            --) break ;;
            -h|--help) has_help=1 ;;
            --to|--to=*) has_to=1 ;;
            --token|--token=*) has_token=1 ;;
          esac
        done

        if [[ "$has_help" == 0 && "$has_to" == 0 ]]; then
          if [[ "$has_token" == 0 && ! -v SUBTUNNEL_TOKEN ]]; then
            SUBTUNNEL_TOKEN="$(< ${lib.escapeShellArg cfg.tokenFile})"
            export SUBTUNNEL_TOKEN
          fi

          shift
          set -- local --to ${lib.escapeShellArg cfg.server} "$@"
        fi
      fi

      exec ${lib.getExe cfg.package} "$@"
    '';
  };
in
{
  options.programs.subtunnel = {
    enable = mkEnableOption "SubTunnel client wrapper";

    package = mkOption {
      type = types.package;
      default = pkgs.subtunnel or (pkgs.callPackage ../../packages/subtunnel { });
      description = "SubTunnel package to wrap.";
    };

    server = mkOption {
      type = types.str;
      example = "subtunnel.throwparty.net:8443";
      description = "Default SubTunnel server address in host:port format.";
    };

    tokenFile = mkOption {
      type = types.str;
      example = "/run/secrets/subtunnel-token";
      description = ''
        Path to a file containing the authentication token. The wrapper reads
        it at runtime for the configured server when neither --token nor
        SUBTUNNEL_TOKEN is supplied. Overriding the server with --to requires
        an explicit --token or SUBTUNNEL_TOKEN. The file must be protected and
        managed separately.
      '';
    };
  };

  config = mkIf cfg.enable {
    home.packages = [ wrapper ];
  };
}
