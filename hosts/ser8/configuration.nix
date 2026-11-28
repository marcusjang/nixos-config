{ pkgs, lib, config, inputs, outputs, ... }:
{
	imports = [
		outputs.nixosModules.default
		inputs.hardware.nixosModules.common-cpu-amd
		inputs.hardware.nixosModules.common-cpu-amd-pstate
		inputs.hardware.nixosModules.common-cpu-amd-zenpower
		inputs.hardware.nixosModules.common-gpu-amd
		inputs.hardware.nixosModules.common-pc-ssd
		inputs.hardware.nixosModules.common-hidpi

		./hardware-configuration.nix
	];

	nixpkgs.overlays = [
		(final: prev: with final; {
			linuxPackages_latest = prev.linuxPackages_latest.extend (_kfinal: kprev: {
				zenpower = kprev.zenpower.overrideAttrs (prevAttrs: {
					inherit (unstable.linuxPackages_latest.zenpower) version src patches;
				});
			});
		})
	];

	environment.systemPackages = with pkgs; [
		vmguard
		unstable.zmk-studio
	];

	boot.loader.systemd-boot.enable = true;
	boot.loader.systemd-boot.configurationLimit = 4;
	boot.loader.efi.canTouchEfiVariables = true;
	boot.kernelPackages = pkgs.linuxPackages_latest;

	boot.extraModulePackages = [
		(config.boot.kernelPackages.it87.overrideAttrs (old: {
			postInstall = ((old.postInstall or "") + ''find $out -name '*.ko' -exec xz {} \;'');
		}))
	];
	boot.kernelParams = [ "acpi_enforce_resources=lax" ];
	boot.kernelModules = [ "coretemp" "it87" ];
	system.modulesTree = lib.mkForce [
		((pkgs.aggregateModules
			(config.boot.extraModulePackages ++ [ config.boot.kernelPackages.kernel.modules ])
		).overrideAttrs {
			ignoreCollisions = true;
		})
	];

	boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

	services.logind.settings.Login = {
		IdleAction = "suspend";
		IdleActionSec = "30m";
		HandlePowerKey = "suspend";
		HandlePowerKeyLongPress = "poweroff";
	};

	programs.dconf = {
		profiles.user.databases = [{
			settings = {
				"org/gnome/settings-daemon/plugins/power" = {
					sleep-inactive-ac-type = "suspend";
				};
			};
		}];
	};

	security.pam.u2f = {
		enable = true;
		control = "sufficient";
		settings = {
			cue = true;
			cue-prompt = "Touch the VeriMark sensor";
			userverification = 1;
		};
	};

	security.pam.services.login-nou2f = {
		u2fAuth = false;
		enableGnomeKeyring = true;
	};

	security.pam.services.gdm-password.text = lib.mkForce (
			let
			hasSession = pkgs.writeShellScript "has-session" ''
			[ "$(${pkgs.systemd}/bin/loginctl show-user "$PAM_USER" -p State --value 2>/dev/null)" = active ]
			'';
			in ''
			auth  [success=ok default=1]  pam_exec.so quiet ${hasSession}
			auth  sufficient              ${pkgs.pam_u2f}/lib/security/pam_u2f.so userverification=1 cue
			auth  substack                login-nou2f
			account   include   login
			password  substack  login
			session   include   login
			''
			);

	networking.hostName = "ser8";
	networking.networkmanager.enable = true;
	time.timeZone = "Asia/Seoul";

	system.stateVersion = "25.05";
}

