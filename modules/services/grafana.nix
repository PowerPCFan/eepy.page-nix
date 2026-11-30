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

            alerting = {
                contactPoints.settings = {
                    apiVersion = 1;
                    contactPoints = [
                        {
                            orgId = 1;
                            name = "Discord";
                            receivers = [
                                {
                                    uid = "discord-alerts";
                                    type = "discord";
                                    settings = {
                                        url = "\${DISCORD_ALERT_WEBHOOK}";
                                    };
                                }
                            ];
                        }
                    ];
                };

                policies.settings = {
                    apiVersion = 1;
                    policies = [
                        {
                            orgId = 1;
                            receiver = "Discord";
                            group_by = [ "alertname" "host" ];
                            group_wait = "30s";
                            group_interval = "5m";
                            repeat_interval = "4h";
                        }
                    ];
                };

                rules.settings = {
                    apiVersion = 1;
                    groups = [
                        {
                            orgId = 1;
                            name = "infrastructure";
                            folder = "Alerts";
                            interval = "1m";
                            rules = [
                                {
                                    uid = "host-down";
                                    title = "Host Down";
                                    condition = "A";
                                    for = "2m";
                                    noDataState = "Alerting";
                                    execErrState = "Alerting";
                                    annotations = {
                                        summary = "Host {{ $labels.host }} ({{ $labels.instance }}) is unreachable.";
                                    };
                                    labels = { severity = "critical"; };
                                    data = [
                                        {
                                            refId = "A";
                                            relativeTimeRange = { from = 300; to = 0; };
                                            datasourceUid = "prometheus";
                                            model = {
                                                expr = "up{job=\"node\"} == 0";
                                                instant = true;
                                                refId = "A";
                                            };
                                        }
                                    ];
                                }
                                {
                                    uid = "systemd-service-down";
                                    title = "Critical Service Down";
                                    condition = "A";
                                    for = "2m";
                                    noDataState = "OK";
                                    execErrState = "Alerting";
                                    annotations = {
                                        summary = "Service {{ $labels.name }} on {{ $labels.host }} is not active.";
                                    };
                                    labels = { severity = "critical"; };
                                    data = [
                                        {
                                            refId = "A";
                                            relativeTimeRange = { from = 300; to = 0; };
                                            datasourceUid = "prometheus";
                                            model = {
                                                expr = "node_systemd_unit_state{name=~\"eepy-page-backend\\.service|postgresql\\.service|pdns\\.service|caddy\\.service|fail2ban\\.service\",state=\"active\"} == 0";
                                                instant = true;
                                                refId = "A";
                                            };
                                        }
                                    ];
                                }
                                {
                                    uid = "disk-space-high";
                                    title = "Disk Usage > 85%";
                                    condition = "A";
                                    for = "5m";
                                    noDataState = "OK";
                                    execErrState = "Alerting";
                                    annotations = {
                                        summary = "Root filesystem on {{ $labels.host }} is over 85% full.";
                                    };
                                    labels = { severity = "warning"; };
                                    data = [
                                        {
                                            refId = "A";
                                            relativeTimeRange = { from = 300; to = 0; };
                                            datasourceUid = "prometheus";
                                            model = {
                                                expr = "(1 - (node_filesystem_avail_bytes{mountpoint=\"/\"} / node_filesystem_size_bytes{mountpoint=\"/\"})) * 100 > 85";
                                                instant = true;
                                                refId = "A";
                                            };
                                        }
                                    ];
                                }
                                {
                                    uid = "memory-usage-high";
                                    title = "Memory Usage > 90%";
                                    condition = "A";
                                    for = "5m";
                                    noDataState = "OK";
                                    execErrState = "Alerting";
                                    annotations = {
                                        summary = "RAM usage on {{ $labels.host }} is over 90%.";
                                    };
                                    labels = { severity = "warning"; };
                                    data = [
                                        {
                                            refId = "A";
                                            relativeTimeRange = { from = 300; to = 0; };
                                            datasourceUid = "prometheus";
                                            model = {
                                                expr = "(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100 > 90";
                                                instant = true;
                                                refId = "A";
                                            };
                                        }
                                    ];
                                }
                            ];
                        }
                    ];
                };
            };
        };
    };

    services.caddy.virtualHosts."grafana.eepy.page".extraConfig = ''
        log
        reverse_proxy 127.0.0.1:3000
    '';
}
