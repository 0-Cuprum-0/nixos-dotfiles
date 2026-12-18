# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:
#	aaaaaaaaaaaaaaaaaaaa

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    
    ];
#MAIN SYS SETTINGS
  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.
#  networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  # Set your time zone.
  time.timeZone = "Europe/Warsaw";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pl_PL.UTF-8";
    LC_IDENTIFICATION = "pl_PL.UTF-8";
    LC_MEASUREMENT = "pl_PL.UTF-8";
    LC_MONETARY = "pl_PL.UTF-8";
    LC_NAME = "pl_PL.UTF-8";
    LC_NUMERIC = "pl_PL.UTF-8";
    LC_PAPER = "pl_PL.UTF-8";
    LC_TELEPHONE = "pl_PL.UTF-8";
    LC_TIME = "pl_PL.UTF-8";
  };
 hardware.keyboard.qmk.enable = true;


nixpkgs.config.android_sdk.accept_license = true;
  xdg.portal = {
	enable = true;
	#xdgOpenPortal = true;
	extraPortals = [
#	      pkgs.xdg-desktop-portal-gnome
	      pkgs.xdg-desktop-portal-gtk
#	      pkgs.xdg-desktop-portal-hyprland
#	      pkgs.xdg-desktop-portal-kde
#	      pkgs.xdg-desktop-portal-wlr
	    ];

  };


  #SERVICES  
  services.xserver = { 
  	enable = false;
	libinput = {
      		enable = true;
      		touchpad = {
        	naturalScrolling = true;  
        	tapping = true;            
        	disableWhileTyping = true; 
      };
    };
};


  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.cuprum = {
    isNormalUser = true;
    description = "cuprum";
    extraGroups = [ "networkmanager" "wheel" "dialout" ];
    packages = with pkgs; [];
  };

#Enable flakes
nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

#INPUT
#Configure console keymap
  console.keyMap = "pl2";


  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "pl";
    variant = "";
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  	vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  	firefox
	htop
	fastfetch
	#latexmk	
	nemo
	pulseaudio
	gcc                                                                                         
        gnumake                                                                                 
	proxychains-ng 
	mitmproxy
        fd                                                                                          

        ripgrep   
	shared-mime-info
	esptool
	discord
	dos2unix
	networkmanager
	wayland
	wayland-protocols
	(python313.withPackages (python-pkgs: [
	    python-pkgs.gtfs-realtime-bindings
	    python-pkgs.requests
	  ]))
	  nixfmt
	  tree
	  #avahi #mDNS
	  via # QMK program	

	  vial# QMK program	


  ];

programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
	libadwaita
      ## Put here any library that is required when running a package
      ## ...
      ## Uncomment if you want to use the libraries provided by default in the steam distribution
      ## but this is quite far from being exhaustive
      ## https://github.com/NixOS/nixpkgs/issues/354513
      # (pkgs.runCommand "steamrun-lib" {} "mkdir $out; ln -s ${pkgs.steam-run.fhsenv}/usr/lib64 $out/lib")
    ];
  };
  ## Uncomment if you used steamrun's libraries
  # nixpkgs.config.allowUnfree = true;

programs.steam = {
  enable = true;
};
#home-manager.users.cuprum = import ./home/home.nix;

# Optional: If you encounter amdgpu issues with newer kernels (e.g., 6.10+ reported issues),
# you might consider using the LTS kernel or a known stable version.
# boot.kernelPackages = pkgs.linuxPackages; # Example for LTS
services.asusd.enable = true;
services.gvfs.enable = true;
services.udisks2.enable = true;
programs.dwl = {
 enable = true;
 package = (pkgs.dwl.override { configH = ./dotfiles/dwl/config.h ;}).overrideAttrs (oldAttrs: {
  buildInputs =
    oldAttrs.buildInputs or []
    ++ [
      pkgs.libdrm
      pkgs.fcft
    ];
  patches = oldAttrs.patches or [] ++ [
    ./bar-0.7.patch
  ];
});
};
services.displayManager.ly = {
 enable = true;
  settings = {
    save = true;
    load = true;

  };
};

services.udev = {
extraRules = ''
  KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="6964", ATTRS{idProduct}=="0075", MODE="0660", GROUP="users", TAG+="uaccess", TAG+="udev-acl" 
'';
  packages = with pkgs; [
    qmk
    qmk-udev-rules # the only relevant
    qmk_hid
    via
    vial
    android-tools
  ]; # packages

}; # udev
#services.xserver.displayManager.lightdm.enable = true;
#services.xserver.windowManager.bspwm.enable = true;
programs.dconf.enable = true;
programs.slock.enable = true;
services.avahi.enable = true;
# Remove sound.enable or set it to false if you had it set previously, as sound.enable is only meant for ALSA-based configurations


# rtkit is optional but recommended
security.rtkit.enable = true;
services.pipewire = {
  enable = true;
  alsa.enable = true;
  alsa.support32Bit = true;
  pulse.enable = true;
  # If you want to use JACK applications, uncomment this
  jack.enable = true;
};
#security.pam.services.i3lock = {};
services.logind = {
	powerKey = "ignore";
};
programs.git = {
    enable = true;
    config = {
      user = {
        name = "0-Cuprum-0";
        email = "imaf77198@gmail.com";
      };
      safe = {
        directory = "/etc/nixos";
      };
    };

};
nix.gc = {
  automatic = true;
  dates = "weekly";
  options = "--delete-older-than 14d";
};


systemd.timers.gtfs_fetcher = {
  wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "5m";
      OnUnitActiveSec = "6h";
      Persistent = true;
      Unit = "gtfs_fetcher.service";
    };
};

systemd.services.gtfs_fetcher = {
  script = ''
    cd /home/cuprum/GTFSAlertsProject/server/
    ${pkgs.python313.withPackages (python-pkgs: [
	python-pkgs.gtfs-realtime-bindings
	python-pkgs.requests

		
    ])



    }/bin/python ./parser.py
    ${pkgs.coreutils}/bin/python ./parser.py
  '';
  serviceConfig = {
    Type = "oneshot";
    User = "cuprum";
  };
};

systemd.services.gtfs_server= {
  description = "Server responsible for sending gtfs data to esp32 project ";
  serviceConfig = {
    User = "cuprum";
    Restart = "always";
  };
  script = ''

  ${pkgs.python313}/bin/python   /home/cuprum/GTFSAlertsProject/server/server_handler.py
  '';
  wantedBy = [ "multi-user.target" ]; # starts after boot
};



systemd.services.downloads_sorting_script= {
  description = "A script that sorts all items in ~/Downloads by file format. ";
  serviceConfig = {
    User = "cuprum";
    Restart = "always";
  };
  script = ''

  ${pkgs.bash}/bin/bash /etc/nixos/home/scripts/downloads.sh
  '';
  wantedBy = [ "multi-user.target" ]; # starts after boot
};

networking.firewall = {
	enable = true;
	allowedTCPPorts = [ 8000 ];


};

nix.optimise.automatic = true;
	

virtualisation.virtualbox.host.enable = true;
users.extraGroups.vboxusers.members = [ "cuprum" ];
#virtualisation.virtualbox.guest.enable = true;
virtualisation.virtualbox.guest.dragAndDrop = true;

virtualisation.docker.enable = true;
# Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
   services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
 #  networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

}
