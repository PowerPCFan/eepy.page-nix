{ lib, ... }:
{
    boot.initrd.availableKernelModules = [ "virtio_pci" "virtio_blk" ];
    boot.initrd.kernelModules = [ ];

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
