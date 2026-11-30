{ ... }:
{
    networking.firewall = {
        allowedTCPPorts = [ 80 443 ];
        allowedUDPPorts = [ 443 ];
    };

    services.caddy = {
        enable = true;
        globalConfig = ''
            servers {
                metrics
            }
        '';
    };
}
