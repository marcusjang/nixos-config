{ pkgs, ... }:
{
	environment.systemPackages = with pkgs; [
		uxplay
		unstable.gnomeExtensions.uxplay-control
	];

	services.avahi = {
		enable = true;
		nssmdns4 = true;
		nssmdns6 = true;
		settings = {
			publish = {
				publish-addresses = true;
				publish-domain = true;
				disable-publishing = false;
				disable-user-service-publishing = false;
			};
		};
		openFirewall = true;
	};

	networking.firewall.allowedTCPPorts = [ 28016 28017 28018 ];
	networking.firewall.allowedUDPPorts = [ 28016 28017 28018 ];
}

