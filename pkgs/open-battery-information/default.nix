{ lib
, stdenv
, fetchFromGitHub
, python3
, makeWrapper
}:

let
  py = python3.withPackages (ps: with ps; [
    pillow
    pyserial
    tkinter
  ]);
in
stdenv.mkDerivation rec {
  pname = "open-battery-information";
  version = "0.2.6-unstable-2026-09-30";

  src = fetchFromGitHub {
    owner = "mnh-jansson";
    repo = "open-battery-information";
    rev = "1ea7ee3a56b48687c3aeb6a268e663ca1522ba44";
    hash = "sha256-KWHBcI+M4i/STf/xIf6x1l9mouV8JjL0F5FC2EpvszU=";
  };

  sourceRoot = "${src.name}/OpenBatteryInformation";

  nativeBuildInputs = [ makeWrapper ];

  # Not strictly required, but fine to keep closure explicit:
  propagatedBuildInputs = [ py ];

  installPhase = ''
    runHook preInstall

    site="$out/${python3.sitePackages}"
    mkdir -p "$site"
    cp -r . "$site/OpenBatteryInformation"

    mkdir -p $out/bin

    makeWrapper ${py}/bin/python $out/bin/open-battery-information \
      --run "cd $site/OpenBatteryInformation" \
      --add-flags "$site/OpenBatteryInformation/main.py" \
      --set PYTHONPATH "$site"

    runHook postInstall
  '';

  meta = {
    description = "Tool for unlocking various batteries and diagnosing them";
    homepage = "https://github.com/mnh-jansson/open-battery-information";
    license = lib.licenses.mit;
    maintainers =
      let m = lib.maintainers or {};
      in lib.optionals (m ? szanko) [ m.szanko ];
    mainProgram = "open-battery-information";
    platforms = lib.platforms.all;
  };
}
