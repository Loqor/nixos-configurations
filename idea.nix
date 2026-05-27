{ pkgs, ... }:

let
    mc-dependencies = with pkgs; [
        libpulseaudio
        libGL
        glfw3-minecraft
        openal
        flite
        (lib.getLib stdenv.cc.cc)

        jetbrains.jdk-no-jcef-21
        zulu17
    ];
in
pkgs.symlinkJoin {
    name = "IntelliJ Minecraft Support";
    paths = [ 
      (pkgs.jetbrains.idea.override {
        vmopts = ''
          -Dnosplash=true
          -Dide.linux.hide.native.title=true
          -Dsun.io.useCanonCaches=false
          -XX:+OmitStackTraceInFastThrow
          -XX:+TieredCompilation
          -XX:+UseCompressedOops
          -XX:+UseCompressedClassPointers
          -XX:+UnlockExperimentalVMOptions
          -XX:+UseCompactObjectHeaders
          -XX:+UseFastAccessorMethods
          -XX:ReservedCodeCacheSize=512m
          -XX:MaxMetaspaceSize=768m
          -XX:+AggressiveOpts
          -XX:+UseStringDeduplication
          -XX:NewRatio=2
          -XX:NewSize=1024m
          -XX:MaxNewSize=2048m
          -XX:+DoEscapeAnalysis
          -XX:+UseCompressedStrings
          -XX:+OptimizeStringConcat
          -XX:+DisableExplicitGC
          -XX:+ExplicitGCInvokesConcurrent
          -XX:+UseStringCache
          -server

          --add-opens=java.base/jdk.internal.org.objectweb.asm=ALL-UNNAMED
          --add-opens=java.base/jdk.internal.org.objectweb.asm.tree=ALL-UNNAMED
          --add-modules jdk.incubator.vector
        '';
      })
    ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
        wrapProgram $out/bin/idea \
        --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath mc-dependencies}
    '';
}
