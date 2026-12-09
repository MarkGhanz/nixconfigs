{ pkgs, ... }:

let
  rocmVersion = "10.2.0";
  rocmFamily = "gfx120X-all"; # change to your GPU family (or "multiarch")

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
      python3
    ];

    # Critical: stripping breaks embedded AMDGPU fatbins / device bitcode
    dontStrip = true;
    dontConfigure = true;
    dontBuild = true;

    # rocgdb ships one binary per Python version (3.10-3.14); only pkgs.python3 is
    # linked above, so ignore the unused Python versions and legacy libcrypt.
    autoPatchelfIgnoreMissingDeps = [
      "libpython3.10.so.1.0"
      "libpython3.11.so.1.0"
      "libpython3.12.so.1.0"
      "libpython3.13.so.1.0"
      "libpython3.14.so.1.0"
      "libcrypt.so.1"
    ];

    sourceRoot = ".";

    installPhase = ''
      runHook preInstall
      mkdir -p "$out"
      cp -a ./* "$out/"

      # Configure clang/clang++ to find NixOS glibc and libstdc++ headers/libs
      cat >> "$out/lib/llvm/bin/rocm.cfg" <<EOF

-cxx-isystem ${pkgs.stdenv.cc.cc}/include/c++/${pkgs.stdenv.cc.cc.version}
-cxx-isystem ${pkgs.stdenv.cc.cc}/include/c++/${pkgs.stdenv.cc.cc.version}/x86_64-unknown-linux-gnu
-idirafter ${pkgs.stdenv.cc.libc.dev}/include
-B${pkgs.stdenv.cc.cc}/lib/gcc/x86_64-unknown-linux-gnu/${pkgs.stdenv.cc.cc.version}
--gcc-toolchain=${pkgs.stdenv.cc.cc}
-B${pkgs.stdenv.cc.libc}/lib/
-L${pkgs.stdenv.cc.cc}/lib/gcc/x86_64-unknown-linux-gnu/${pkgs.stdenv.cc.cc.version}
-L${pkgs.stdenv.cc.cc.lib}/lib
-L${pkgs.stdenv.cc.cc.libgcc}/lib
-L${pkgs.stdenv.cc.libc}/lib
-Wl,-dynamic-linker=${pkgs.stdenv.cc.libc}/lib/ld-linux-x86-64.so.2
-Wl,-rpath,${pkgs.stdenv.cc.cc.lib}/lib
-Wl,-rpath,${pkgs.stdenv.cc.cc.libgcc}/lib
EOF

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
