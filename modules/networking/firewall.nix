{ ... }:
{
    networking.firewall = {
        enable = true;
        # todo: move these to the services that require them
        allowedTCPPorts = [ 22 53 80 443 ];
        allowedUDPPorts = [ 53 51820 ];
    };
}
