{ pkgs, ... }:
{
    imports = [
        ./nix.nix
        ./sops.nix
        ./ssh.nix
        ./users.nix
    ];

    time.timeZone = "UTC";
    environment.variables.EDITOR = "nano";

    environment.systemPackages = with pkgs; [
        git vim tmux ncdu lsof ripgrep curl wget nmap
        jq unzip zip rsync tree htop tcpdump dnsutils
    ];
}
