{
  lib,
  buildGoModule,
  pkg-config,
  makeWrapper,
  sdl3,
  sdl3-ttf,
  wayland,
  libx11,
  fontconfig,
  src,
  # Optional: controller button glyphs. Without it, mapped keys show text labels.
  promptfont ? null,
}:

buildGoModule {
  pname = "gamepad-osk";
  version = "2.1.1";

  inherit src;

  # go.mod has no dependencies (go.sum is empty), so there is nothing to vendor.
  vendorHash = null;

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  # cgo links these through pkg-config: sdl3, sdl3-ttf, wayland-client, x11
  buildInputs = [
    sdl3
    sdl3-ttf
    wayland
    libx11
  ];

  # Upstream tests have not been checked against the Nix sandbox.
  doCheck = false;

  # The Promptfont path is hardcoded to the Arch location.
  postPatch = lib.optionalString (promptfont != null) ''
    substituteInPlace fonts.go \
      --replace-fail '/usr/share/fonts/TTF/promptfont.ttf' \
                     '${promptfont}/share/fonts/truetype/promptfont.ttf'
  '';

  postInstall = ''
    install -Dm644 config.example $out/share/gamepad-osk/config
    # The label font is found through fc-match on NixOS, so it must be on PATH.
    wrapProgram $out/bin/gamepad-osk --prefix PATH : ${lib.makeBinPath [ fontconfig ]}
  '';

  meta = {
    description = "Gamepad-controlled on-screen keyboard for Linux (Wayland layer-shell, uinput injection)";
    homepage = "https://github.com/0x90shell/gamepad-osk";
    license = lib.licenses.mit;
    mainProgram = "gamepad-osk";
    platforms = lib.platforms.linux;
  };
}
