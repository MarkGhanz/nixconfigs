{ pkgs, ... }:

let
  rocmVersion = "10.2.0";
  rocmFamily = "gfx110X-all"; # change to your GPU family (or "multiarch")

  rocm = pkgs.stdenvNoCC.mkDerivation {
    pname = "rocm-therock";
    version = rocmVersion;

    src = pkgs.fetchurl {
      url = "https://stable.repo.amd.com/rocm/core/tarball/therock-dist-linux-${rocmFamily}-${rocmVersion}.tar.gz";
      hash = "sha256-z3XKN4htzZAE+ms32kHP804bDIZaR3zLdqNcVTxI8x0="; # replace with prefetch hash
    };

    nativeBuildInputs = with pkgs; [
      autoPatchelfHook
    ];

    buildInputs = with pkgs; [
      stdenv.cc.cc.lib
      libdrm
      numactl
      elfutils
      zlib
      zstd
      xz
      ncurses
      libxml2
      openssl
      libffi
    ];

    # Critical: stripping breaks embedded AMDGPU fatbins / device bitcode
    dontStrip = true;
    dontConfigure = true;
    dontBuild = true;

    # Optional: if the tarball includes optional bindings (e.g. MPI/Python) you don't need,
    # add any reported missing .so names here after the first build attempt.
    autoPatchelfIgnoreMissingDeps = [ ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -a ./* "$out/"
      runHook postInstall
    '';
  };

  # OpenCL ICD pointing at ROCm 10.2 instead of nixpkgs' 7.2.4 clr.icd
  rocmOpenclIcd = pkgs.writeTextDir
    "etc/OpenCL/vendors/amdocl64.icd"
    "${rocm}/lib/libamdocl64.so\n";
in
{
  hardware.graphics.extraPackages = [
    rocmOpenclIcd
  ];

  environment.systemPackages = [
    rocm
    pkgs.clinfo
  ];

  systemd.tmpfiles.rules = [
    "L+ /opt/rocm - - - - ${rocm}"
  ];

  environment.variables = {
    ROCM_PATH = "/opt/rocm";
    HIP_PATH = "/opt/rocm";
  };
}
