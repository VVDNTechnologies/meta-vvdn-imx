# meta-vvdn-imx

Yocto BSP layer for the VVDN i.MX95 SOM, based on the NXP i.MX Linux BSP.

## Supported SoMs

| SoM       | Machine          |
|-----------|------------------|
| imx95-som | `imx95-vvdn-som` |

## Branches

| Branch       | Yocto release    |
|--------------|------------------|
| `whinlatter` | 5.3 (whinlatter) |

Releases are tagged as `imx95-som-vX.Y.Z`.

## Getting the source

Use the BSP manifest, which fetches this layer together with the NXP and
Yocto layers:
https://github.com/VVDNTechnologies/meta-vvdn-manifest

```
mkdir imx95-som-bsp && cd imx95-som-bsp
repo init -u https://github.com/VVDNTechnologies/meta-vvdn-manifest.git \
          -b vvdn-imx-whinlatter -m releases/imx95-som-v1.0.0.xml
repo sync
```

## Setting up and building

From the top of the workspace, run the setup script (`repo sync` links it
there from `tools/vvdn-imx-setup.sh`):

```
. ./vvdn-imx-setup.sh
```

The script:

1. Asks for the VVDN SOM model.
2. Asks for the image (press Enter for `vvdn-image-weston`):
   `vvdn-image-weston` (Weston desktop, `recipes-core/images/`) or
   `core-image-minimal` (console only).
3. Creates `build-<machine>` with the NXP setup script, which asks you to
   accept the NXP EULA (see below). If the build directory already exists,
   it only sets up the environment again.
4. Adds the `meta-vvdn-imx` layer to `conf/bblayers.conf`.
5. Asks whether to start the build, then runs `bitbake <image>`.

The default distro is `vvdn-imx-xwayland` (`conf/distro/`): NXP's
`fsl-imx-xwayland` without Qt, Xen and Jailhouse. Set `DISTRO` before
running the script to use another one. Images are written to
`build-<machine>/tmp/deploy/images/<machine>/`.

To build again later in a new shell:

```
. ./vvdn-imx-setup.sh            # choose the same model, or
. ./setup-environment build-imx95-vvdn-som
bitbake vvdn-image-weston
```

## NXP EULA

The first time a build directory is created, the NXP setup script shows
the NXP End User License Agreement (EULA). Scroll to the end of the text
with the Space key and answer `y` to accept it. The build cannot continue
without it: the BSP includes NXP binary components (firmware, GPU and VPU
libraries) that are licensed under the EULA. The full text is in
`sources/meta-freescale/EULA`.

## License

MIT, see [COPYING.MIT](COPYING.MIT).
