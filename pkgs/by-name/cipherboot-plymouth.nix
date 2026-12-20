{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  python3,
  dejavu_fonts,
  noto-fonts-cjk-sans,
  # one of: ghost, neon, cipher
  variant ? "neon",
  # optional text rendered in the center of the splash (max 16 chars)
  signature ? "",
}:
stdenvNoCC.mkDerivation {
  pname = "cipherboot-plymouth-${variant}";
  version = "0-unstable-2026-08-23";

  src = fetchFromGitHub {
    owner = "Atharva013";
    repo = "CipherBoot-Plymouth";
    rev = "fa5bb924750cf952e963983dd2a191f6bfac14b0";
    hash = "sha256-hTqe/+AebX2CARWa/yF8fFSG2c5ZFz/QPm/CblRqaIw=";
  };

  nativeBuildInputs = [ (python3.withPackages (ps: [ ps.pillow ])) ];

  # The rain charset contains katakana, which DejaVu lacks, so prefer Noto Sans Mono CJK.
  postPatch = ''
    substituteInPlace scripts/generate_frames.py \
      --replace-fail '# Debian / Ubuntu / Zorin' \
        '"${noto-fonts-cjk-sans}/share/fonts/opentype/noto-cjk/NotoSansMonoCJK-VF.otf.ttc",' \
      --replace-fail /usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf \
        ${dejavu_fonts}/share/fonts/truetype/DejaVuSansMono.ttf
  '';

  buildPhase = ''
    runHook preBuild
    rm -r theme/assets
    python3 scripts/generate_frames.py --all \
      --variant ${lib.escapeShellArg variant} \
      --signature ${lib.escapeShellArg signature} \
      --seed 42
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    dir=$out/share/plymouth/themes/cipherboot-${variant}
    mkdir -p $dir
    cp -r theme/CipherBoot.script theme/assets $dir/
    cp theme/CipherBoot-${variant}.plymouth $dir/cipherboot-${variant}.plymouth \
      || cp theme/CipherBoot.plymouth $dir/cipherboot-${variant}.plymouth
    sed -i "s@/usr/share/plymouth/themes/CipherBoot@$dir@" $dir/cipherboot-${variant}.plymouth
    runHook postInstall
  '';

  meta = {
    description = "Cyberpunk cipher-rain Plymouth boot splash";
    homepage = "https://github.com/Atharva013/CipherBoot-Plymouth";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ fpletz ];
    platforms = lib.platforms.linux;
  };
}
