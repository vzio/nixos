{ config, pkgs, ... }:
{	
	environment.systemPackages = with pkgs; [
		helix
		wine
		git
		alacritty
		zellij
		gh
		appimage-run
		bolt-launcher
		fastfetch
		discord
		spotify
		thunderbird
		rustc
		cargo
		rustfmt
		clippy
		rust-analyzer
		clang
		vscode-langservers-extracted
		libreoffice-qt
		obsidian
		wl-clipboard
		zed-editor
		claude-code
	];

	programs.firefox.enable = true;
	programs.steam = {
		enable =  true;
		remotePlay.openFirewall = true;
		dedicatedServer.openFirewall = true;
		extraPackages = with pkgs; [
			vulkan-loader
			libGL
			mesa
		];
	};
	programs.gamescope.enable = true;

	programs.appimage.enable = true;
	programs.appimage.binfmt = true;
}
