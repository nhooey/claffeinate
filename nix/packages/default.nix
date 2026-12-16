{
  lib,
  pkgs,
}:
let
  claffeinate = pkgs.stdenv.mkDerivation {
    pname = "claffeinate";
    # The plugin manifest holds the one version for both.
    inherit (lib.importJSON ../../.claude-plugin/plugin.json) version;
    src = lib.fileset.toSource {
      root = ../..;
      fileset = lib.fileset.unions [
        ../../bin/claffeinate
        ../../share/claffeinate/defaults.conf
      ];
    };
    nativeBuildInputs = [ pkgs.makeWrapper ];
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      install -Dm755 bin/claffeinate $out/bin/claffeinate
      # The script finds it as ../share/claffeinate/defaults.conf.
      install -Dm644 share/claffeinate/defaults.conf \
        $out/share/claffeinate/defaults.conf
      wrapProgram $out/bin/claffeinate \
        --prefix PATH : ${lib.makeBinPath [ pkgs.jq ]}
      runHook postInstall
    '';
    meta = {
      description = "Tag caffeinate(1) instances with the Claude Code tab that owns them";
      platforms = lib.platforms.darwin;
      mainProgram = "claffeinate";
    };
  };
in
{
  default = claffeinate;
  inherit claffeinate;
}
