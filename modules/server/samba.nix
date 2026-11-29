{ pkgs, lib, config, ... }:
let
    setPassword = pkgs.writeShellScript "samba-set-password" ''
        set -euo pipefail
        smb_password="$(${lib.getExe' pkgs.coreutils "cat"} ${config.sops.secrets."user/samba/password".path})"
        ${lib.getExe' pkgs.coreutils "echo"} -e "$smb_password\n$smb_password\n" |
        ${lib.getExe' pkgs.samba "smbpasswd"} -sa ${config.users.users."samba".name}
    '';
in	
{
	sops.secrets."user/samba/password" = {
		mode = "0400";
		restartUnits = [ "samba-smbd.service" ];
	};

	users.users."samba" = {
		isSystemUser = true;
		group = "nas";
		hashedPasswordFile = config.sops.secrets."user/samba/password".path;
	};

	systemd.services.samba-smbd.serviceConfig.ExecStartPre = [
		"${setPassword}"
	];

	services.avahi = {
		enable = true;
		nssmdns4 = true;
		nssmdns6 = true;
		settings = {
			publish = {
				publish-addresses = true;
				publish-domain = true;
				publish-hinfo = true;
				publish-workstation = true;
				disable-publishing = false;
				disable-user-service-publishing = false;
			};
		};
		openFirewall = true;
	};

	services.samba = {
		package = pkgs.samba4Full;
		enable = true;
		openFirewall = true;
		nmbd.enable = false;
		winbindd.enable = false;
		settings = {
			global = {
				"server role" = "standalone server";
				"security" = "user";
				"map to guest" = "Bad User";
				"guest account" = "marcus";
				"disable netbios" = "yes";
				"smb ports" = "445";
				"server min protocol" = "SMB3";

				"use sendfile" = "yes";        # zero-copy reads (only when unsigned/unencrypted)
				"server multi channel support" = "yes";
				"strict locking" = "no";

				"hosts allow" = "127.0.0.0/8 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16";
				"hosts deny" = "0.0.0.0/0";

				"force user" = "samba";
				"force group" = "nas";
				"create mask" = "0664";
				"directory mask" = "0775";

				"vfs objects" = "catia fruit streams_xattr";
				"fruit:metadata" = "stream";
				"fruit:model" = "MacSamba";
				"fruit:nfs_aces" = "no";
				"fruit:posix_rename" = "yes";
				"fruit:veto_appledouble" = "no";
				"fruit:wipe_intentionally_left_blank_rfork" = "yes";
				"fruit:delete_empty_adfiles" = "yes";
			};
			"share" = {
				"path" = "/share";
				"browseable" = "yes";
				"read only" = "no";
				"guest ok" = "no";
				"valid users" = "samba";
			};
		};
	};

	services.samba-wsdd = {
		enable = true;
		openFirewall = true;
	};
}
