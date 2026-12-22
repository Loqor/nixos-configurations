{ pkgs, ... }:

let
  mc-dependencies = with pkgs; [
    libpulseaudio libGL glfw3-minecraft openal alsa-lib flite
    vulkan-loader vulkan-volk vulkan-tools vulkan-headers
    wayland udev libdecor
    xorg.libX11 xorg.libXext xorg.libXcursor xorg.libXrandr xorg.libXxf86vm
    (lib.getLib stdenv.cc.cc)
  ];

  idea = pkgs.intellij-idea;
  exe = baseNameOf (pkgs.lib.getExe idea);
in
pkgs.symlinkJoin {
  name = "IntelliJ-Minecraft-Support";
  paths = [ idea ];
  nativeBuildInputs = [ pkgs.makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/${exe} \
      --prefix LD_LIBRARY_PATH : ${pkgs.addDriverRunpath.driverLink}/lib \
      --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath mc-dependencies} \
      --prefix PATH : ${pkgs.lib.makeBinPath [ pkgs.pciutils ]}

    # keep the old command name working
    ln -s $out/bin/${exe} $out/bin/idea
  '';
}
