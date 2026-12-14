# OrangeFox Nadeko kit — Redmi 9A (blossom)

This overlay adds a Nadeko Sengoku-inspired dark theme and a manual GitHub Actions build for the existing `fox_12.1` device tree.

## Apply to the device-tree repository

Extract this archive into the root of your cloned `android_device_xiaomi_blossom-OFOX` repository, preserving paths:

```bash
unzip -o Nadeko-OrangeFox-blossom-kit.zip -d .
git status --short
```

Review the added files, then commit and push them to the repository branch that contains this workflow (normally `fox_12.1`):

```bash
git add README.md .github ci recovery/root/twres
git commit -m "blossom: add Nadeko OrangeFox theme and GitHub Actions build"
git push
```

## Run the build

Open the repository's **Actions** tab, select **OrangeFox - Nadeko (blossom)**, and run the workflow manually. It syncs OrangeFox `fox_12.1`, installs the device tree, applies the Nadeko theme, and builds `twrp_blossom-eng` with `recoveryimage`.

The build output is uploaded as an Actions artifact named `OrangeFox-Nadeko-blossom-*`. The main image is `OrangeFox-Nadeko-blossom-recovery.img`.

## Theme details

- Sengoku Nadeko-inspired splash artwork and About-page portrait.
- Dark plum background, lavender-violet accent, and muted pink highlights.
- Existing OrangeFox resource/widget definitions are retained; the CI script recolors the existing dark style rather than replacing control definitions.
- Splash artwork is 540×1200 and under the device tree's existing `OF_SPLASH_MAX_SIZE=130` limit.

## Build assumptions

- Device: Xiaomi Redmi 9A, codename `blossom`.
- OrangeFox manifest: `fox_12.1`.
- Device tree path: `device/xiaomi/blossom`.
- Dedicated recovery partition: target `recoveryimage`.
- GitHub Actions runner: `ubuntu-24.04`, with the same compressed Btrfs workspace approach used by the existing ROM CI.

The current `OF_SCREEN_H=2400` setting is deliberately left unchanged: the recovery theme uses scaled coordinates, so it should not be blindly replaced with the physical panel height.
