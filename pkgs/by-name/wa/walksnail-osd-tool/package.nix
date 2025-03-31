{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  libGL,
  libxkbcommon,
  openssl,
  wayland,
  xorg,
  stdenv,
  ffmpeg,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "walksnail-osd-tool";
  version = "dev";

  src = fetchFromGitHub {
    owner = "avsaase";
    repo = "walksnail-osd-tool";
    rev = "b2aecde17999461b156fb76e05c114d88416bb68";
    hash = "sha256-pAfInLwlm5LOpmXApfxR5WuM1tSZMJF8TSgjAj9J99M=";
  };

  patches = [
    ./0001-Disable-vergen.patch
  ];

  useFetchCargoVendor = true;
  cargoHash = "sha256-AcQasXO4F6XPz/JEwE/Unov3xogXT8vkioy+aNJf7sU=";

  nativeBuildInputs = [
    makeWrapper
    pkg-config
  ];

  buildInputs = [
    libGL
    libxkbcommon
    openssl
    wayland
    xorg.libX11
    xorg.libXcursor
    xorg.libXi
  ];

  postFixup = ''
    patchelf $out/bin/walksnail-osd-tool \
      --add-rpath ${
      lib.makeLibraryPath [
        libGL
        libxkbcommon
        wayland
      ]
    }

    wrapProgram $out/bin/walksnail-osd-tool \
      --set PATH ${
      lib.makeBinPath [
        ffmpeg
      ]
    }
  '';

  env = {
    VERGEN_RUSTC_SEMVER = "0.3.0";
    VERGEN_CARGO_TARGET_TRIPLE = stdenv.hostPlatform.rust.rustcTarget;
    GIT_VERSION = finalAttrs.src.rev;
    GIT_COMMIT_HASH = lib.substring 0 7 finalAttrs.src.rev;
  };

  meta = {
    # description = "Vector Search Engine for the next generation of AI applications";
    # longDescription = ''
    #   Expects a config file at config/config.yaml with content similar to
    #   https://github.com/qdrant/qdrant/blob/master/config/config.yaml
    # '';
    # homepage = "https://github.com/qdrant/qdrant";
    # license = lib.licenses.asl20;
    # maintainers = with lib.maintainers; [ dit7ya ];
  };
})
