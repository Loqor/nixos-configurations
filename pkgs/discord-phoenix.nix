# https://update.sunbird.tools/discord.json
# https://assets.sunbird.tools/version.json
# https://discord.com/api/updates/distributions/phoenix/manifests/latest?channel=stable&platform=linux&arch=x64
{ pkgs, ... }:

let
  sunbird = pkgs.fetchurl {
    name = "sunbird";
    url = "https://assets.sunbird.tools/plugins/libphoenix-linux-x86_64.so";
    hash = "sha256-1jDMrnetupFr+vohsyFXzsV6aSYYzQ1JDnBsc3xcq5w=";
  };

  discord-unwrapped = pkgs.stdenv.mkDerivation (final: {
    pname = "discord-phoenix-unwrapped";
    version = "2.0.101652";

    src = pkgs.fetchurl {
      url = "https://stable.dl2.discordapp.net/distro/phoenix/stable/linux/x64/${final.version}/full.distro";
      hash = "sha256-UXd5pUiBUTFOCiiwI3ZQm+iWwF7L/iNf0GJpO/kaZN0=";
    };

    nativeBuildInputs = [ pkgs.brotli ];

    dontUnpack = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall

      mkdir -p $out
      ${pkgs.brotli}/bin/brotli -dc < $src \
        | tar -x -C $out --strip-components=1 files

      runHook postInstall
    '';

    meta = {
      description = "Discord Phoenix";
      homepage = "https://discord.com";
      license = pkgs.lib.licenses.unfree;
      platforms = [ "x86_64-linux" ];
      mainProgram = "discord-phoenix";
    };
  });

  name = "discord-phoenix";
  binaryName = name;
  desktopItem = pkgs.makeDesktopItem {
    inherit name;
    exec = "${binaryName} %U";
    icon = "discord";
    desktopName = "Discord";
    genericName = discord-unwrapped.meta.description;
    categories = [ "Network" "InstantMessaging" ];
    mimeTypes = [ "x-scheme-handler/discord" ];
  };
in
pkgs.buildFHSEnv {
  inherit name desktopItem;
  inherit (discord-unwrapped) version meta;

  extraInstallCommands = ''
    mkdir -p $out/share
    # ln -sfn ${discord-unwrapped}/share/applications $out/share/applications
    #ln -sfn ${discord-unwrapped}/share/icons $out/share/icons

    install -Dm444 \
      ${desktopItem}/share/applications/${name}.desktop \
      $out/share/applications/${name}.desktop
  '';

  # https://codeberg.org/claymorwan/discord-phoenix-flake/src/branch/main/package.nix
  targetPkgs = pkgs: with pkgs; [
    sunbird
    curl

    libxkbcommon

    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-libav

    libva

    wayland
    libpulseaudio
    pipewire
    alsa-lib
    vulkan-loader
  ];

  runScript = "${discord-unwrapped}/bin/${binaryName}";

  profile = ''
    export LD_PRELOAD="${sunbird}''${LD_PRELOAD:+:$LD_PRELOAD}"
  '';
}
