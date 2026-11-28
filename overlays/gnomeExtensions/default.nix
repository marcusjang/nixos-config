final: prev: with final; {
	gnomeExtensions = prev.gnomeExtensions // {
		rounded-window-corners-native = unstable.gnomeExtensions.rounded-window-corners-native;
		#power-off-options = callPackage ./power-off-options {};
		gnome-brightness-control = callPackage ./gnome-brightness-control {};
		quick-settings-tweaker = callPackage ./quick-settings-tweaker {};
		sleep-through-notifications = callPackage ./sleep-through-notifications {};
		lockscreen-extension = callPackage ./lockscreen-extension {};
	};
}
