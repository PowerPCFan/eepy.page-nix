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
            # Uncomment once node_exporter is running on primary over WireGuard:
            # {
            #     job_name = "primary-node";
            #     static_configs = [
            #         { targets = [ "10.100.0.1:9100" ]; }
            #     ];
            # }
        ];
    };
}
