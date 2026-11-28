{ ... }:
{
    # Only allow log ingestion over WireGuard (never public internet)
    networking.firewall.interfaces.wg0.allowedTCPPorts = [ 3100 ];

    services.loki = {
        enable = true;
        configuration = {
            auth_enabled = false;
            analytics.reporting_enabled = false;

            server = {
                http_listen_address = "0.0.0.0";
                http_listen_port = 3100;
                grpc_listen_address = "127.0.0.1";
                grpc_listen_port = 9096;
            };

            common = {
                instance_addr = "127.0.0.1";
                path_prefix = "/var/lib/loki";
                replication_factor = 1;
                ring.kvstore.store = "inmemory";
                storage.filesystem = {
                    chunks_directory = "/var/lib/loki/chunks";
                    rules_directory = "/var/lib/loki/rules";
                };
            };

            schema_config.configs = [
                {
                    from = "2026-01-01";
                    store = "tsdb";
                    object_store = "filesystem";
                    schema = "v13";
                    index = {
                        prefix = "index_";
                        period = "24h";
                    };
                }
            ];

            compactor = {
                working_directory = "/var/lib/loki/compactor";
                retention_enabled = true;
                delete_request_store = "filesystem";
            };

            limits_config = {
                retention_period = "720h"; # 30 days
                reject_old_samples = true;
                reject_old_samples_max_age = "168h"; # 7 days
            };
        };
    };
}
