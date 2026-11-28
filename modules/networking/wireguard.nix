{ config, hostname, ... }:
{
    sops.secrets.wireguard_private_key = {
        sopsFile = ../../secrets/${hostname}.yaml;
    };

    networking.firewall.allowedUDPPorts = [ 51820 ];

    networking.wireguard.interfaces.wg0 = {
        listenPort = 51820;
        privateKeyFile = config.sops.secrets.wireguard_private_key.path;
    };
}
