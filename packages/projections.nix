final: previous: {
  projections = previous.rustPlatform.buildRustPackage rec {
    pname = "projections";
    version = "0.3.2";

    src = previous.fetchFromGitHub {
      owner = "githubnext";
      repo = "projections";
      rev = "ee1e9b80a2f989171409e26b799bbc797f554cb0";
      hash = "sha256-NDX48gilxYBee1p51k2E4WZWch0FtqdeTQun9RlgZiI=";
    };

    cargoHash = "sha256-0q93LJHy+OSDTQqdsIpU44Am2uRLAHFkOgJJ0pMYcS4=";
    cargoBuildFlags = ["-p" "projections-cli"];
    nativeBuildInputs = [previous.nodejs_26 previous.rustup previous.wasm-pack previous.binaryen previous.cacert];

    preBuild = ''
      export HOME="$TMPDIR/home"
      mkdir -p "$HOME"
      export NODE_EXTRA_CA_CERTS=${previous.cacert}/etc/ssl/certs/ca-bundle.crt
      npm ci --ignore-scripts --registry=https://registry.npmjs.org/
      rustup target add wasm32-unknown-unknown
      npm run build
    '';

    buildPhase = ''
      runHook preBuild
      PROJECTIONS_EMBED_HELPERS=1 cargo build --locked --release -p projections-cli
      runHook postBuild
    '';

    installPhase = ''
      mkdir -p "$out/bin"
      cp "target/release/projections" "$out/bin/projections"
    '';

    doCheck = false;

    meta = {
      description = "Review code changes through customizable codebase projections";
      homepage = "https://github.com/githubnext/projections";
      license = previous.lib.licenses.mit;
      mainProgram = "projections";
      platforms = previous.lib.platforms.linux ++ previous.lib.platforms.darwin;
    };
  };
}
