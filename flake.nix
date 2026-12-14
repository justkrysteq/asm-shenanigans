{
	description = "Microsoft Assembly Development Shell";

	inputs = {
		nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
	};

	outputs = { nixpkgs, ... }:
	let
		pkgs = nixpkgs.legacyPackages.x86_64-linux;
	in
	{
		devShells.x86_64-linux.default = pkgs.mkShell {
			packages = with pkgs; [
				gnumake lld clang
				wineWow64Packages.stable
				dosbox

				# Aliases
				(writeShellScriptBin "c" "make clean")
				(writeShellScriptBin "a" "make run-x86/$1")
				(writeShellScriptBin "a64" "make run-x64/$1")
			];
		};
	};
}
