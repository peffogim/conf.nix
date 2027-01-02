# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:

{
	imports =
		[ # Include the results of the hardware scan.
		./hardware-configuration.nix
		];

# Use the systemd-boot EFI boot loader.
	boot.loader.systemd-boot.enable = true;
	boot.loader.efi.canTouchEfiVariables = true;
# temporary file system, /tmp resides in ram
	boot.tmp.useTmpfs = true;


	nixpkgs.config.allowUnfree = true;
	programs.steam.enable = true;

	hardware.graphics = 
	{
		enable = true;
		enable32Bit = true;
	};

# Use latest kernel.
	boot.kernelPackages = pkgs.linuxPackages_latest;

# networking.hostName = "nixos"; # Define your hostname.

# Configure network connections interactively with nmcli or nmtui.
	networking.networkmanager.enable = true;

# Set your time zone.
	time.timeZone = "Europe/Rome";

	hardware.pulseaudio.enable = false;
	services.pipewire = {
		enable = true;
		alsa.enable = true;
		alsa.support32Bit = true;
		pulse.enable = true;
		jack.enable = true;
	};

	services.flatpak.enable = true;
	xdg.portal = 
	{
		enable = true;
		extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
		config.common.default = [ "gtk" ];
	};

	systemd.services.flatpak-repo = {
		wantedBy = [ "multi-user.target" ];
		path = [ pkgs.flatpak ];
		script = ''
			flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
			'';
	};

# Enable the X11 windowing system.
	services.xserver.enable = true;
	services.libinput.enable = true;
	services.xserver.displayManager.startx.enable = true;

	services.xserver.windowManager.dwm = {
		enable = true;
		package = pkgs.dwm.overrideAttrs (oldAttrs: {
				src = pkgs.fetchFromGitHub {
				owner = "peffogim";
				repo = "dwm";
				rev = "3ff06fc1ab667cd135d99690a216ee12e7e5d8b9";
				hash = "sha256-oQ2XR0Pz/8wMQ1Jq4L257fT82vQkWp1VcK4hwv3in3U=";
				};
				});
	};



# Configure keymap in X11
# services.xserver.xkb.layout = "us";
# services.xserver.xkb.options = "eurosign:e,caps:escape";

# Enable CUPS to print documents.
# services.printing.enable = true;

# Enable touchpad support (enabled default in most desktopManager).
# services.libinput.enable = true;

#Define a user account. Don't forget to set a password with ‘passwd’.
	users.users.gioele = {
		isNormalUser = true;
		extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
	};

	programs.slock.enable = true;

	programs.zsh = 
	{
		enable = true;

		shellAliases = 
		{
			nrs = "sudo nixos-rebuild switch";
		};

		oh-my-zsh = 
		{
			enable = true;
			plugins = [ "sudo" ];
			theme = "robbyrussell";
		};

	};
	users.defaultUserShell = pkgs.zsh;

# List packages installed in system profile.
# You can use https://search.nixos.org/ to find more packages (and options).
	environment.systemPackages = with pkgs; 
	[
		neovim
			vim
			git
			dmenu
			xclip
			xsel
			xorg-server
			librewolf
			gcc
			gnumake
			alacritty
			picom
			pavucontrol
			unzip 
			lemonbar-xft
	];

	fonts.packages = with pkgs; 
	[
		nerd-fonts.jetbrains-mono
	];

	nix.gc = {
		automatic = true;
		dates = "weekly"; # es. daily, weekly, monthly
			options = "--delete-older-than 30d";
	};

	nix.settings.auto-optimise-store = true;
# Some programs need SUID wrappers, can be configured further or are
# started in user sessions.
# programs.mtr.enable = true;
# programs.gnupg.agent = {
#   enable = true;
#   enableSSHSupport = true;
# };

# List services that you want to enable:

# Enable the OpenSSH daemon.
# services.openssh.enable = true;

# Open ports in the firewall.
# networking.firewall.allowedTCPPorts = [ ... ];
# networking.firewall.allowedUDPPorts = [ ... ];
# Or disable the firewall altogether.
# networking.firewall.enable = false;

# Copy the NixOS configuration file and link it from the resulting system
# (/run/current-system/configuration.nix). This is useful in case you
# accidentally delete configuration.nix.
# system.copySystemConfiguration = true;

# This option defines the first version of NixOS you have installed on this particular machine,
# and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
#
# Most users should NEVER change this value after the initial install, for any reason,
# even if you've upgraded your system to a new NixOS release.
#
# This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
# so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
# to actually do that.
#
# This value being lower than the current NixOS release does NOT mean your system is
# out of date, out of support, or vulnerable.
#
# Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
# and migrated your data accordingly.
#
# For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
	system.stateVersion = "26.11"; # Did you read the comment?

}

