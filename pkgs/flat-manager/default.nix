{ lib
, rustPlatform
, fetchFromGitHub
, pkg-config
, glib
, openssl
, postgresql
, stdenv
, darwin
, ostree-full
}:

let
  # Oldest rustc the locked dependencies accept (lock_api, parking_lot).
  # Raise it when an update fails with "rustc X is not supported".
  minRust = "1.95";
in
rustPlatform.buildRustPackage rec {
  pname = "flat-manager";
  version = "0.5.4";

  src = fetchFromGitHub {
    owner = "flatpak";
    repo = "flat-manager";
    rev = version;
    hash = "sha256-HF5ejPYZx2jcR32XKQUR56aVzxjaUaMY7kVMnmzq6Ts=";
  };

  cargoHash = "sha256-TwA6ZzOro7U36yTEYMM/1zPORQG7WayKeBs7/BJeg5o=";

  nativeBuildInputs = [
    pkg-config
  ];


  buildInputs = [
    glib
    openssl
    postgresql
    ostree-full
  ] ++ lib.optionals stdenv.isDarwin [
    darwin.apple_sdk.frameworks.Security
    darwin.apple_sdk.frameworks.SystemConfiguration
  ];

  meta = {
    description = "Manager for flatpak repositories";
    homepage = "https://github.com/flatpak/flat-manager";
    license = with lib.licenses; [ asl20 mit ];
    maintainers =
      let m = lib.maintainers or {};
      in lib.optionals (m ? szanko) [ m.szanko ];
    mainProgram = "flat-manager";
    # Too old a toolchain in this nixpkgs (e.g. 25.11): ci.nix skips broken packages.
    broken = lib.versionOlder rustPlatform.rust.rustc.version minRust;
  };
}
