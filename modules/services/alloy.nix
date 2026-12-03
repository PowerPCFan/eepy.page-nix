{ config, ... }:
{
    services.alloy = {
        enable = true;
        extraFlags = [
            "--disable-reporting"
            "--server.http.listen-addr=127.0.0.1:12345"
        ];
    };

    systemd.services.alloy.serviceConfig = {
        SupplementaryGroups = [ "systemd-journal" ];
    };

    environment.etc."alloy/config.alloy".text = ''
        loki.relabel "journal" {
            forward_to = []

            rule {
                source_labels = ["__journal__systemd_unit"]
                regex = "(sshd|fail2ban|caddy|grafana|prometheus|loki|pdns)\\.service"
                action = "keep"
            }

            rule {
                source_labels = ["__journal__systemd_unit"]
                target_label = "unit"
            }

            rule {
                source_labels = ["__journal_priority_keyword"]
                target_label = "level"
            }
        }

        loki.source.journal "systemd" {
            max_age = "12h"
            relabel_rules = loki.relabel.journal.rules
            forward_to = [loki.write.local.receiver]
            labels = {
                job  = "systemd-journal",
                host = "${config.networking.hostName}",
            }
        }

        loki.write "local" {
            endpoint {
                url = "http://127.0.0.1:3100/loki/api/v1/push"
            }
        }
    '';
}
