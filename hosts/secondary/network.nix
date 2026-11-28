{
    networking.useDHCP = false;
    networking.usePredictableInterfaceNames = false;
    networking.interfaces.eth0 = {
        ipv4.addresses = [{ address = "62.83.150.160"; prefixLength = 22; }];
        ipv6.addresses = [{ address = "2a03:4000:1c:18c7:432:c5ff:fef8:eb13"; prefixLength = 64; }];
    };
    networking.defaultGateway = { address = "62.83.148.1"; interface = "eth0"; };
    networking.defaultGateway6 = { address = "fe80::1"; interface = "eth0"; };
    networking.nameservers = [ "1.1.1.1" "1.0.0.1" ];
}
