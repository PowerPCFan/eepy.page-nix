{ config, ... }:
let
    sshKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ1kjDjh7xEeyZuy41lwOQqhwxTNLTxE4DcD975DaOA2 charlie@charlie-laptop-kubuntu"
    ];
in
{
    sops.secrets.eepy_password_hash = {
        neededForUsers = true;
    };

    users.mutableUsers = false;

    users.users.eepy = {
        isNormalUser = true;
        extraGroups = [ "wheel" ];
        hashedPasswordFile = config.sops.secrets.eepy_password_hash.path;
        openssh.authorizedKeys.keys = sshKeys;
    };

    users.users.root.openssh.authorizedKeys.keys = sshKeys;
}
