final: prev: with final; {
	goofcord = (prev.unstable.goofcord.override {
		electron = final.electron_44;
	}).overrideAttrs (finalAttrs: prevAttrs: {
		inherit (prevAttrs) pname;
		version = "2.3.2";
		src = fetchFromGitHub {
			owner = "Milkshiift";
			repo = "GoofCord";
			tag = "v${finalAttrs.version}";
			hash = "sha256-LvMzcThKx3VXB6dG4VuB6OolO/kFm98pq0M6ENk79Zs=";
		};
		node-modules = let
			goofcord = finalAttrs;
		in prevAttrs.node-modules.overrideAttrs (finalAttrs: prevAttrs: {
			inherit (goofcord) version src;
			pname = goofcord.pname + "-modules";

			outputHash = {
				x86_64-linux = "sha256-a40b2uPTTwq2znT+2FlmNjHlQlW2p4Y/MtvVq4r11a0=";
				aarch64-linux = "sha256-Hbj5eLfRR9XpZLuRYBpjMrhd2MO+yNEhmh5WArgs/3k=";
			}.${stdenv.hostPlatform.system} or (throw "Unsupported system ${stdenv.hostPlatform.system}");
		});
		nativeBuildInputs = prevAttrs.nativeBuildInputs ++ [ pkgs.jq ];
		buildPhase = lib.replaceStrings [
			"cp -r "
			"electron-builder/out"
			"-c.npmRebuild"
		] [
			"cp -rL "
			"electron-builder/dist"
			"-c.nativeModules.npmRebuild"
		] prevAttrs.buildPhase;
		desktopItems = [
			((builtins.elemAt prevAttrs.desktopItems 0).override {
				icon = "discord";
				startupWMClass = "io.github.milkshiift.GoofCord";
			})
		];
	});
}

