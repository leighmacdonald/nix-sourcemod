{
  stdenv,
  fetchurl,
  lib,
  unzip,
  ...
}:
stdenv.mkDerivation {
  pname = "sourcemod";
  version = "1.13.0-git7517";

  # Platform-specific source and hash
  src = fetchurl {
    # master/1.13 dev branch build, pinned (updated automatically)
    url =
      if stdenv.hostPlatform.isLinux then
        "https://github.com/alliedmodders/sourcemod/releases/download/1.13.0.7517/sourcemod-1.13.0-git7517-linux.tar.gz"
      else
        "https://github.com/alliedmodders/sourcemod/releases/download/1.13.0.7517/sourcemod-1.13.0-git7517-windows.zip";
    sha256 =
      if stdenv.hostPlatform.isLinux then
        "sha256-wAWdURZ80VLPRY/zsGkLcleABe6RFFO3OD0y64atN5I="
      else
        "sha256-pw4tWJ1KI2J0MrDksAEekWRxDVfkkU5DCCZp29Y8Iw8=";
  };

  dontConfigure = true;
  dontBuild = true;
  dontUnpack = true;

  nativeBuildInputs = if stdenv.hostPlatform.isLinux then [ ] else [ unzip ];

  installPhase =
    if stdenv.hostPlatform.isLinux then
      ''
        runHook preInstall
        mkdir -p $out
        # Upstream tarball has top-level addons/ + cfg/; extract straight into $out
        tar -xzf $src -C $out
        # Create bin/ with symlinks to the actual binary locations
        mkdir -p $out/bin
        ln -s ../addons/sourcemod/scripting/spcomp $out/bin/spcomp
        ln -s ../addons/sourcemod/scripting/spcomp64 $out/bin/spcomp64
        runHook postInstall
      ''
    else
      ''
        runHook preInstall
        mkdir -p $out
        # Upstream zip has top-level addons/ + cfg/; extract straight into $out
        unzip -q $src -d $out
        # Create bin/ with copies to the actual binary locations (Windows uses .exe)
        mkdir -p $out/bin
        cp $out/addons/sourcemod/scripting/spcomp.exe $out/bin/spcomp.exe
        cp $out/addons/sourcemod/scripting/spcomp64.exe $out/bin/spcomp64.exe
        runHook postInstall
      '';

  meta = {
    description = "SourceMod - Source engine scripting and administration (1.13 dev branch)";
    homepage = "https://www.sourcemod.net/";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux ++ lib.platforms.windows;
    mainProgram = "spcomp64";
    # Binary release ships both 32-bit (spcomp, .so/.dll) and 64-bit (spcomp64, .so/.dll) artifacts.
  };
}
