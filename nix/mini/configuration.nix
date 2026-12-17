{ pkgs, config, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../shared/system/base.nix
    ../shared/system/user.nix
    ../shared/system/syncthing.nix
  ];

  boot.loader.grub = {
    enable = true;
    zfsSupport = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
    mirroredBoots = [
      { devices = [ "nodev" ]; path = "/boot"; }
    ];
  };
  boot.zfs.forceImportRoot = false;

  networking.hostId = "8425e349";
  networking.hostName = "mini";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Brussels";
  i18n.defaultLocale = "en_US.UTF-8";

  fileSystems."/srv/red".options  = [ "noatime" "nofail" "x-systemd.device-timeout=10" ];

  services.zfs.autoScrub.enable = true;
  services.zfs.zed.settings = {
    ZED_EMAIL_ADDR = [ "matteo@mailfence.com" ];
    ZED_NOTIFY_VERBOSE = true;
    ZED_NOTIFY_INTERVAL_SECS = 3600;
    ZED_SCRUB_AFTER_RESILVER = true;
  };

  age.secrets.msmtp-password.file = ../secrets/msmtp-password.age;

  programs.msmtp = {
    enable = true;
    defaults = {
      auth = true;
      tls = true;
      tls_starttls = false;
    };
    accounts.default = {
      host = "smtp.mailfence.com";
      port = 465;
      user = "matteo@mailfence.com";
      from = "matteo@mailfence.com";
      passwordeval = "cat ${config.age.secrets.msmtp-password.path}";
    };
  };

  services.openssh.enable = true;

  services.tailscale = {
    enable = true;
    permitCertUid = "caddy";
  };

  services.syncthing = {
    dataDir = "/srv/media/syncthing";
  };
  users.users.syncthing.homeMode = "750";

  services.transmission = {
    enable = true;
    settings = {
      download-dir = "/srv/media/transmission";
      incomplete-dir-enabled = false;
      rpc-host-whitelist = "seed.mini.home";
    };
  };

  hardware.graphics = {
    enable = true;
    extraPackages = [ pkgs.intel-media-driver pkgs.intel-compute-runtime-legacy1 ];
  };
  boot.kernelParams = [ "i915.enable_guc=2" ];
  environment.systemPackages = [ pkgs.libva-utils ];

  services.jellyfin.enable = true;
  users.users.jellyfin.extraGroups = [ "render" "video" "syncthing" ];

  services.navidrome = {
    enable = true;
    settings = {
      Address = "127.0.0.1";
      Port = 4533;
      MusicFolder = "/srv/media/syncthing/Music";
    };
  };
  users.users.navidrome.extraGroups = [ "syncthing" ];

  age.secrets.miniflux-admin-credentials.file = ../secrets/miniflux-admin-credentials.age;

  services.miniflux = {
    enable = true;
    config = {
      LISTEN_ADDR = "localhost:8027";
      BASE_URL = "https://rss.home";
    };
    adminCredentialsFile = config.age.secrets.miniflux-admin-credentials.path;
  };

  services.caddy = {
    enable = true;
    virtualHosts."sync.mini.home".extraConfig = ''
      reverse_proxy http://127.0.0.1:8384 {
          header_up Host "127.0.0.1"
      }
      bind 100.69.195.97
      tls internal
    '';
    virtualHosts."seed.mini.home".extraConfig = ''
      reverse_proxy http://127.0.0.1:9091
      bind 100.69.195.97
      tls internal
    '';
    virtualHosts."stream.mini.home".extraConfig = ''
      reverse_proxy http://127.0.0.1:8096
      bind 100.69.195.97
      tls internal
    '';
    virtualHosts."music.mini.home".extraConfig = ''
      reverse_proxy http://127.0.0.1:4533
      bind 100.69.195.97
      tls internal
    '';
    virtualHosts."rss.home".extraConfig = ''
      reverse_proxy http://127.0.0.1:8027
      bind 100.69.195.97
      tls internal
    '';
  };

  boot.kernel.sysctl."net.ipv4.ip_nonlocal_bind" = 1;
  networking.firewall.allowedTCPPorts = [ 80 443 ];
  networking.firewall.allowedUDPPorts = [];

  system.stateVersion = "26.05";
}
