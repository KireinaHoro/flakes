self: { config, pkgs, lib, ... }:

{
  networking.domain = "g.jsteward.moe";

  users.users.jsteward = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQCoZdntY4uf9cnvIxy2aLE6URgzVTp5wLMBCU+HAq9e2t28GkgEl/QSr1K3aloGZ411YcbvQNv5yqx6tmrZjaOixefC6JKXU9agBNVZvhE6AUHNT3U97kmOiyEL3/HY2hGP9cR8sIfErI27+4a1W778CA6ARkBegvhWZ3NlwSol+RnR710x4lH6m7BsW2a9u/PC8JJPo2PJJrIjw7H8OcPUSZScE9/ztragghWhzdU+2Wsw/vwOdQDzg05518Xv+X92zc25F9CW/QD1f3DM0lonscljfHPvPazU7P7Px88o+W8d1Sik7bPwvct8Ce4iKcn0s4GNpbIoBVLdsrbdcrrM9Ge7ba/3UYRPkiTze3TLyrKJAAGtZ/lnXBBMhAzZxKVLairmhf/UZzaFYYTht7iDwXfAZCaZbz18yDOnj6zeGR97ZEhNlgFdF6z3AfYaTPLTYdKMUL41rpbj8Ipawg9tg7amcRZ/sdlepq6e47wUZv7f2h1z+xA4afSCMbDi/VjyIi918iymKLZX28CDvaAUJFoLus0JTenVGZ/xJx9Ngi+YOfBVnpP95xG9kW9kl0FR4KBdcOOC+folad69gFFOyi/GNaZO/k/zr+gf67P3TDm1yVkakF9Ey5qb8lD4ACtWTVIolUcrRhbYJJ9Su0uhS7wo+izXz7waAXHrRdyC5Q== cardno:000606940203"
    ];
  };
  services.openssh = {
    enable = true;
    extraConfig = ''StreamLocalBindUnlink yes'';

    settings = {
      KexAlgorithms = [ "mlkem768x25519-sha256" ];

      HostKeyAlgorithms = lib.concatStringsSep "," [
        "ssh-mldsa44-ed25519"
        "rsa-sha2-512"
        "rsa-sha2-256"
      ];

      PubkeyAcceptedAlgorithms = lib.concatStringsSep "," [
        "ssh-ed25519"  # this one will probably have to go
        "ssh-mldsa44-ed25519"
        "rsa-sha2-512"
        "rsa-sha2-256"
      ];
    };
  };

  system.configurationRevision = if self ? rev then self.rev else "dirty";

  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      keep-outputs = true;
      keep-derivations = true;
    };
    optimise.automatic = true;
    gc = {
      automatic = true;
      dates = "03:15";
      options = "--delete-older-than 15d";
    };
  };

  environment = {
    systemPackages = with pkgs; [
      vim wget tmux htop ripgrep bat git git-lfs
      direnv nix-direnv pciutils file
    ];
    interactiveShellInit = ''
      eval "$(direnv hook bash)"
    '';
    variables.EDITOR = "vim";
    pathsToLink = [ "/share/nix-direnv" ];
  };

  systemd.network.enable = true;

  security.acme = {
    acceptTerms = true;
    defaults = {
      email = "i+acme@jsteward.moe";
      keyType = "rsa4096";
    };
  };

  programs.mosh.enable = true;

  nixpkgs = {
    config = {
      permittedInsecurePackages = [ "squid-7.0.1" ];
      allowUnfree = true;
    };
    overlays = [ self.overlays.default ];
  };

  boot.enableContainers = false;
}
