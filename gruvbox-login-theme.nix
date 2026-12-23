{ stdenvNoCC }:

stdenvNoCC.mkDerivation {
	pname = "gruvbox-login-theme";
	version = "0.0.1";
	src = ./gruvbox-login-theme;

	installPhase = ''
		mkdir -p $out/share/sddm/themes/gruvbox-login-theme
		cp -r ./* $out/share/sddm/themes/gruvbox-login-theme/
	'';
}
