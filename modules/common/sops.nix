{ ... }:
{
    sops = {
        defaultSopsFile = ../../secrets/common.yaml;
        age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
        secrets.eepy_password_hash.neededForUsers = true;
    };
}
