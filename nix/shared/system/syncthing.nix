{ config, ... }:
{
  age.secrets.syncthing-gui-password = {
    file = ../../secrets/syncthing-gui-password.age;
    owner = config.services.syncthing.user;
  };

  services.syncthing = {
    enable = true;
    openDefaultPorts = true;
    overrideDevices = false;
    overrideFolders = false;
    guiPasswordFile = config.age.secrets.syncthing-gui-password.path;
    settings.gui.user = "matteo";
  };
}
