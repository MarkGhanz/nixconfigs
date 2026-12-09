{ pkgs, ... }:

let
  rocm = pkgs.symlinkJoin {
    name = "rocm";
    paths = with pkgs.rocmPackages; [
      rocm-core
      rocm-runtime
      rocm-device-libs
      rocm-comgr
      rocm-cmake
      rocminfo
      rocm-smi

      # HIP
      clr
      hipcc
      hipify

      # Math libraries
      rocblas
      hipblas
      hipblaslt
      rocfft
      hipfft
      rocsolver
      hipsolver
      rocsparse
      hipsparse
      rocrand
      hiprand

      # Machine learning
      miopen
      rccl
    ];
  };
in
{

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
