
{
  description = "Veyronix - Standalone NixBSD Configuration";

  inputs.nixbsd.url = "github:nixos-bsd/nixbsd";

  outputs = { self, nixbsd, ... }:
    let
      system = "x86_64-freebsd";

      veyronix = nixbsd.lib.nixbsdSystem {
        modules = [
          ({ config, lib, pkgs, ... }: {

            # System
            nixpkgs.hostPlatform = system;
            system.stateVersion = "26.11";
            networking.hostName = "veyronix";

            # Users
            users.users.root.initialPassword = "toor";

            users.users.bestie = {
              isNormalUser = true;
              description = "Veyronix User";
              extraGroups = [ "wheel" ];
              initialPassword = "toor";
            };

            # Networking
            networking.dhcpcd.wait = "background";

            # Boot
            boot.loader.stand-freebsd.enable = true;

            # Filesystems
            fileSystems."/" = {
              device = "/dev/gpt/nixos";
              fsType = "ufs";
            };

            fileSystems."/boot" = {
              device = "/dev/msdosfs/ESP";
              fsType = "msdosfs";
            };

            # SSH
            services.sshd.enable = true;

            # Desktop
            hardware.opengl.enable = true;

            services.dbus.enable = true;

            services.xserver = {
              enable = true;

              displayManager.lightdm.enable = true;
              displayManager.defaultSession = "xfce";

              desktopManager.xfce.enable = true;
              exportConfiguration = true;
            };

            # Nix
            nix.settings = {
              trusted-users = [ "@wheel" ];
              experimental-features = [
                "nix-command"
                "flakes"
              ];
            };

            # Packages
            environment.systemPackages = with pkgs; [
              git
              vim
              neovim
              curl
              wget
              htop
              tmux
              fish
              tree
              unzip
              zip
            ];

            # VM
            virtualisation.vmVariant.virtualisation.diskImage =
              "./${config.system.name}.qcow2";
          })
        ];
      };

    in {
      nixbsdConfigurations.veyronix = veyronix;

      packages.${system}.default =
        veyronix.config.system.build.vm;
    };
}
