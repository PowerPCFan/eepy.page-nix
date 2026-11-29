{ ... }:
{
    services.uptime-kuma = {
        enable = true;
        settings = {
            HOST = "127.0.0.1";
            PORT = "3001";
        };
    };

    services.caddy.virtualHosts."status.eepy.page".extraConfig = ''
        reverse_proxy 127.0.0.1:3001
    '';
}
