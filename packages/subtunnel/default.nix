{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage {
  pname = "subtunnel";
  version = "0.3.2";

  src = fetchFromGitHub {
    owner = "ozankasikci";
    repo = "subtunnel";
    tag = "v0.3.2";
    hash = "sha256-PJIYSc0t3nWnOvjL8G2A4aGbC9GUI6jmYNR3QTCJMBk=";
  };

  cargoHash = "sha256-ydZHosOUvmD6OlViqZq+FubRma9V8upsXbEM/lirM74=";

  cargoBuildFlags = [
    "--package"
    "subtunnel"
  ];
  cargoInstallFlags = [
    "--package"
    "subtunnel"
  ];

  doCheck = false;

  meta = {
    description = "Self-hosted ngrok alternative written in Rust";
    homepage = "https://subtunnel.dev";
    license = lib.licenses.mit;
    mainProgram = "subtunnel";
  };
}
