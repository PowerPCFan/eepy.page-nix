{ ... }:
{
    services.prometheus = {
        enable = true;
        listenAddress = "127.0.0.1";
        port = 9090;
        retentionTime = "30d";
        extraFlags = [
            "--storage.tsdb.retention.size=5GB"
        ];

        scrapeConfigs = [
            {
                job_name = "prometheus";
                static_configs = [
                    { targets = [ "127.0.0.1:9090" ]; }
                ];
            }
            {
                job_name = "node";
                static_configs = [
                    {
                        targets = [ "127.0.0.1:9100" ];
                        labels = { host = "secondary"; };
                    }
                    {
                        targets = [ "10.100.0.1:9100" ];
                        labels = { host = "primary"; };
                    }
                ];
            }
            {
                job_name = "postgres";
                static_configs = [
                    {
                        targets = [ "10.100.0.1:9187" ];
                        labels = { host = "primary"; };
                    }
                ];
            }
            {
                job_name = "pdns";
                metrics_path = "/metrics/pdns";
                static_configs = [
                    {
                        targets = [ "10.100.0.1:9199" ];
                        labels = { host = "primary"; };
                    }
                ];
            }
            {
                job_name = "pdns-secondary";
                static_configs = [
                    {
                        targets = [ "127.0.0.1:8081" ];
                        labels = { host = "secondary"; };
                    }
                ];
            }
            {
                job_name = "caddy";
                metrics_path = "/metrics/caddy";
                static_configs = [
                    {
                        targets = [ "10.100.0.1:9199" ];
                        labels = { host = "primary"; };
                    }
                ];
            }
            {
                job_name = "caddy-secondary";
                static_configs = [
                    {
                        targets = [ "127.0.0.1:2019" ];
                        labels = { host = "secondary"; };
                    }
                ];
            }
        ];
    };
}
