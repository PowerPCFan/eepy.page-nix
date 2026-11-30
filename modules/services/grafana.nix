{ config, hostname, ... }:
{
    sops.secrets.grafana_admin_password = {
        sopsFile = ../../secrets/${hostname}.yaml;
        owner = "grafana";
        mode = "0400";
    };

    sops.secrets.grafana_secret_key = {
        sopsFile = ../../secrets/${hostname}.yaml;
        owner = "grafana";
        mode = "0400";
    };

    sops.secrets.discord_alert_webhook = {
        sopsFile = ../../secrets/${hostname}.yaml;
    };

    sops.templates."grafana-alerts.env" = {
        content = ''
            DISCORD_ALERT_WEBHOOK=${config.sops.placeholder.discord_alert_webhook}
        '';
    };

    systemd.services.grafana.serviceConfig = {
        EnvironmentFile = config.sops.templates."grafana-alerts.env".path;
    };

    services.grafana = {
        enable = true;

        settings = {
            server = {
                http_addr = "127.0.0.1";
                http_port = 3000;
                domain = "grafana.eepy.page";
                root_url = "https://grafana.eepy.page/";
            };

            security = {
                admin_user = "admin";
                admin_password = "$__file{${config.sops.secrets.grafana_admin_password.path}}";
                secret_key = "$__file{${config.sops.secrets.grafana_secret_key.path}}";
                disable_gravatar = true;
                cookie_secure = true;
            };

            users = {
                allow_sign_up = false;
            };

            analytics = {
                reporting_enabled = false;
                check_for_updates = false;
            };
        };

        provision = {
            enable = true;
            datasources.settings.datasources = [
                {
                    name = "Prometheus";
                    type = "prometheus";
                    uid = "prometheus";
                    access = "proxy";
                    url = "http://127.0.0.1:9090";
                    isDefault = true;
                }
                {
                    name = "Loki";
                    type = "loki";
                    uid = "loki";
                    access = "proxy";
                    url = "http://127.0.0.1:3100";
                }
            ];

            dashboards.settings.providers = [
                {
                    name = "default";
                    type = "file";
                    disableDeletion = true;
                    options.path = ./grafana-dashboards;
                }
            ];
        };
    };

    services.caddy.virtualHosts."grafana.eepy.page".extraConfig = ''
        reverse_proxy 127.0.0.1:3000
    '';
}
