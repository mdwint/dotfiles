let
  matteo = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILLnTJFBFR8+WHdIElSNEb8jfGWtSiTv46/yp1q36BWM";
  raspberrypi = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAoOVzKtiHZ//WitopMA2ZtFAqnNjBX9boKsmpY9xj5Q";
  mini = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA8MJ4RJw1XJCZjad1b+LgCBz6P0l1Nq5MDJkVeL1HeZ";
in
{
  "miniflux-admin-credentials.age".publicKeys = [ matteo mini ];
  "msmtp-password.age".publicKeys = [ matteo mini ];
  "syncthing-gui-password.age".publicKeys = [ matteo raspberrypi mini ];
}
