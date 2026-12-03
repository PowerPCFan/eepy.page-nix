{ ... }:
{
    imports = [
        ./disk.nix
        ./hardware-configuration.nix
        ./network.nix
        ../../modules/networking/wireguard.nix
        ../../modules/services/alloy.nix
        ../../modules/services/caddy.nix
        ../../modules/services/fail2ban.nix
        ../../modules/services/gatus.nix
        ../../modules/services/grafana.nix
        ../../modules/services/loki.nix
        ../../modules/services/node-exporter.nix
        ../../modules/services/powerdns.nix
        ../../modules/services/prometheus.nix
    ];

    networking.hostName = "secondary";

    networking.wireguard.interfaces.wg0 = {
        ips = [ "10.100.0.2/24" ];
        peers = [
            {
                publicKey = "3JEV1rcQj0RoK+V06jcA3s2i/mxaJ6W7QQ88e9ZDMBw=";
                allowedIPs = [ "10.100.0.1/32" ];
                endpoint = "159.195.16.172:51820";
                persistentKeepalive = 25;
            }
        ];
    };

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
