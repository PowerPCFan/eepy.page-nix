{ pkgs, ... }:
{
    networking.firewall = {
        allowedTCPPorts = [ 53 ];
        allowedUDPPorts = [ 53 ];
    };

    services.powerdns = {
        enable = true;
        extraConfig = ''
            launch=gsqlite3
            gsqlite3-database=/var/lib/powerdns/pdns.sqlite3
            gsqlite3-dnssec=yes

            secondary=yes
            autosecondary=yes
            allow-notify-from=10.100.0.1/32
            allow-axfr-ips=
            only-notify=

            webserver=yes
            webserver-address=127.0.0.1
            webserver-port=8081
            webserver-allow-from=127.0.0.1,::1
        '';
    };

    systemd.services.pdns = {
        serviceConfig = {
            StateDirectory = "powerdns";
        };
        preStart = ''
            if [ ! -f /var/lib/powerdns/pdns.sqlite3 ]; then
                ${pkgs.sqlite}/bin/sqlite3 /var/lib/powerdns/pdns.sqlite3 < ${pkgs.pdns}/share/doc/pdns/schema.sqlite3.sql
            fi
            ${pkgs.sqlite}/bin/sqlite3 /var/lib/powerdns/pdns.sqlite3 \
                "INSERT OR IGNORE INTO supermasters (ip, nameserver, account) VALUES ('10.100.0.1', 'ns1.eepy.page', 'primary');"
        '';
    };
}
