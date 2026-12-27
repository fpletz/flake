{
  lib,
  config,
  osConfig,
  pkgs,
  ...
}:
{
  options.bpletza.workstation.nvidia = lib.mkOption {
    type = lib.types.bool;
    default = config.bpletza.workstation.wayland && (osConfig.bpletza.workstation.nvidia or false);
  };

  config = lib.mkIf config.bpletza.workstation.nvidia {
    wayland.windowManager.sway = {
      extraOptions = [ "--unsupported-gpu" ];
    };

    # has the NVIDIA driver libraries in its runpath, needed to load NVML
    programs.btop.package = pkgs.btop-cuda;

    home.packages = [ pkgs.nvtop ];

    home.sessionVariables = {
      WLR_RENDERER = "vulkan";
      WLR_NO_HARDWARE_CURSORS = 1;
      # OpenGL Variables
      GBM_BACKEND = "nvidia-drm";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      # libva stuff
      MOZ_DISABLE_RDD_SANDBOX = 1;
    };
  };
}
