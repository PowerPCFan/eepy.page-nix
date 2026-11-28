{ config, lib, pkgs, ... }:
{
    sops.secrets.abuseipdb_api_key = { };

    environment.etc."fail2ban/action.d/abuseipdb-sops.local".text = ''
        [Definition]
        norestored = 1
        actionstart =
        actionstop =
        actioncheck =
        actionban = ${pkgs.curl}/bin/curl -sSf "https://api.abuseipdb.com/api/v2/report" -H "Accept: application/json" -H "Key: $(${pkgs.coreutils}/bin/cat ${config.sops.secrets.abuseipdb_api_key.path})" --data-urlencode "comment=<abuseipdb_comment>" --data-urlencode "ip=<ip>" --data "categories=<abuseipdb_category>"
        actionunban =

        [Init]
        abuseipdb_category = 18,22
        abuseipdb_comment = fail2ban(${config.networking.hostName}): Abusive activity detected
    '';

    services.fail2ban = {
        enable = true;
        maxretry = 5;
        bantime = "12h";

        ignoreIP = [
            "127.0.0.1/8"
            "::1"
            "192.168.0.0/16"
            "172.16.0.0/12"
            "10.0.0.0/8"
        ];

        daemonSettings = {
            Definition = {
                dbpurgeage = "2w";
            };
        };

        jails = {
            sshd = {
                settings = {
                    enabled = true;
                    mode = "aggressive";
                    backend = "systemd";
                    maxretry = 5;
                    findtime = "10m";
                    bantime = "12h";
                    action = lib.mkForce ''
                        %(action_)s
                                abuseipdb-sops[abuseipdb_category="18,22", abuseipdb_comment="fail2ban(${config.networking.hostName}): Repeated SSH brute force attack detected"]'';
                };
            };

            recidive = {
                settings = {
                    enabled = true;
                    backend = "systemd";
                    filter = "recidive";
                    journalmatch = "_SYSTEMD_UNIT=fail2ban.service";
                    banaction = "%(banaction_allports)s";
                    maxretry = 3;
                    findtime = "1d";
                    bantime = "2w";
                };
            };
        };
    };
}
