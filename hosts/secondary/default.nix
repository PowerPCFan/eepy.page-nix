{ ... }:
{
    imports = [
        ./disk.nix
        ./hardware-configuration.nix
        ./network.nix
        ../../modules/services/fail2ban.nix
    ];

    networking.hostName = "secondary";

    boot.loader.grub = {
        enable = true;
        efiSupport = true;
        efiInstallAsRemovable = true;
    };
    boot.loader.efi.canTouchEfiVariables = false;
    boot.initrd.systemd.enable = true;
    services.qemuGuest.enable = true;

    # TODO: this + disk.nix: switch from swap partition to swapfile??
    boot.kernel.sysctl."vm.swappiness" = 10;

    system.stateVersion = "26.05";
}
