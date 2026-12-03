{ config, hostname, ... }:
let
    discordAlert = [
        { type = "discord"; }
    ];
in
{
    sops.secrets.discord_alert_webhook = {
        sopsFile = ../../secrets/${hostname}.yaml;
    };

    sops.templates."gatus.env" = {
        content = ''
            DISCORD_ALERT_WEBHOOK=${config.sops.placeholder.discord_alert_webhook}
        '';
    };

    services.gatus = {
        enable = true;
        environmentFile = config.sops.templates."gatus.env".path;
        settings = {
            alerting.discord = {
                webhook-url = "\${DISCORD_ALERT_WEBHOOK}";
                default-alert = {
                    enabled = true;
                    failure-threshold = 3;
                    success-threshold = 2;
                    send-on-resolved = true;
                };
            };

            web = {
                address = "127.0.0.1";
                port = 3001;
            };

            storage = {
                type = "sqlite";
                path = "/var/lib/gatus/data.db";
            };

            ui = {
                title = "eepy.page status";
                header = "eepy.page status";
                dashboard-heading = "eepy.page status";
                description = "Status page for eepy.page services";
                dashboard-subheading = "This page shows the status of most of eepy.page's core services and infrastructure. This instance is running on our Germany VPS, so expect response times for US-based services (API, NS1, Weblate, Admin Panel) to be 100-300ms higher than usual.";
                default-sort-by = "group";
                logo = "https://www.eepy.page/favicon.svg";
                logo-link = "https://www.eepy.page";
                favicon = {
                    default = "https://www.eepy.page/favicon.ico";
                    size16x16 = "https://www.eepy.page/favicon.png";
                    size32x32 = "https://www.eepy.page/favicon.png";
                };
                buttons = [
                    {
                        name = "eepy.page";
                        link = "https://www.eepy.page";
                    }
                    {
                        name = "Support";
                        link = "https://www.eepy.page/support";
                    }
                ];
            };

            metrics = true;

            endpoints = [
                {
                    name = "Frontend";
                    group = "Core";
                    url = "https://www.eepy.page";
                    interval = "1m";
                    alerts = discordAlert;
                    conditions = [
                        "[STATUS] == 200"
                        "[CERTIFICATE_EXPIRATION] > 72h"
                    ];
                }
                {
                    name = "Backend (API)";
                    group = "Core";
                    url = "https://api.eepy.page/status";
                    interval = "1m";
                    alerts = discordAlert;
                    conditions = [
                        "[STATUS] == 200"
                        "[CERTIFICATE_EXPIRATION] > 72h"
                        "[RESPONSE_TIME] < 1000"
                    ];
                }
                {
                    name = "🇺🇸 NS1 - Domain Resolution";
                    group = "Core";
                    url = "159.195.16.172";
                    interval = "1m";
                    alerts = discordAlert;
                    dns = {
                        query-name = "testing.eepy.page";
                        query-type = "A";
                    };
                    conditions = [
                        "[DNS_RCODE] == NOERROR"
                        "[BODY] == 192.0.2.0"
                        "[RESPONSE_TIME] < 400"
                    ];
                }
                {
                    name = "🇩🇪 NS2 - Domain Resolution";
                    group = "Core";
                    url = "62.83.150.160";
                    interval = "1m";
                    alerts = discordAlert;
                    dns = {
                        query-name = "testing.eepy.page";
                        query-type = "A";
                    };
                    conditions = [
                        "[DNS_RCODE] == NOERROR"
                        "[BODY] == 192.0.2.0"
                        "[RESPONSE_TIME] < 200"
                    ];
                }
                {
                    name = "Admin Panel";
                    group = "Services";
                    url = "https://panel.eepy.page/up";
                    interval = "1m";
                    alerts = discordAlert;
                    conditions = [
                        "[STATUS] == 200"
                        "[CERTIFICATE_EXPIRATION] > 72h"
                        "[BODY] == pat(*Application up*)"
                    ];
                }
                {
                    name = "Weblate";
                    group = "Services";
                    url = "https://weblate.eepy.page";
                    interval = "1m";
                    alerts = discordAlert;
                    conditions = [
                        "[STATUS] == 200"
                        "[CERTIFICATE_EXPIRATION] > 72h"
                    ];
                }
                {
                    name = "Docs";
                    group = "Services";
                    url = "https://docs.eepy.page";
                    interval = "1m";
                    alerts = discordAlert;
                    conditions = [
                        "[STATUS] == 200"
                        "[CERTIFICATE_EXPIRATION] > 72h"
                    ];
                }
                {
                    name = "Grafana";
                    group = "Services";
                    url = "https://grafana.eepy.page/api/health";
                    interval = "1m";
                    alerts = discordAlert;
                    conditions = [
                        "[STATUS] == 200"
                        "[CERTIFICATE_EXPIRATION] > 72h"
                        "[RESPONSE_TIME] < 500"
                        "[BODY].database == ok"
                    ];
                }
                {
                    name = "[Third-Party] Resend (Backend email service)";
                    group = "External Dependencies";
                    url = "https://resend-status.com/api/v1/summary";
                    interval = "10m";
                    conditions = [
                        "[STATUS] == 200"
                        "len([BODY].ongoing_incidents) == 0"
                    ];
                }
            ];
        };
    };

    systemd.services.gatus.serviceConfig = {
        StateDirectory = "gatus";
    };

    services.caddy.virtualHosts."status.eepy.page".extraConfig = ''
        log
        reverse_proxy 127.0.0.1:3001
    '';
}
