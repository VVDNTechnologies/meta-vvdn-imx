# i.MX95 VVDN SOM kernel changes (applied ONLY when MACHINE = imx95-vvdn-som)

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# --------------------------------------------------
# VVDN SOM device tree
# --------------------------------------------------
# The DTB to build is set by KERNEL_DEVICETREE in conf/machine/imx95-vvdn-som.conf.

VVDN_DTS_FILE:imx95-vvdn-som = "imx95-vvdn-smarc-som.dts"

SRC_URI:append:imx95-vvdn-som = " file://imx95-vvdn-smarc-som.dts"

# --------------------------------------------------
# ITE IT62633 LVDS to HDMI bridge driver
# --------------------------------------------------
#  0001  driver source (drivers/gpu/drm/bridge/ite-it62633.c)
#  0002  Kconfig / Makefile entries (CONFIG_DRM_ITE_IT62633)
SRC_URI:append:imx95-vvdn-som = " \
    file://imx95/0001-drm-bridge-add-ite-it62633-lvds-hdmi-driver.patch \
    file://imx95/0002-drm-bridge-add-ite-it62633-kconfig-makefile.patch \
"

# --------------------------------------------------
# Ethernet: ENETC port 2 with carrier RTL8251B PHY (2500BASE-X)
# --------------------------------------------------
#  0003  ENETC4 / XPCS / Realtek RTL8251B 2500BASE-X rate adaptor
#  0004  RTL8251B: optionally stop answering on MDIO address 0
SRC_URI:append:imx95-vvdn-som = " \
    file://imx95/0003-net-enetc4-xpcs-realtek-rtl8251b-2500basex.patch \
    file://imx95/0004-net-phy-realtek-rtl8251b-disable-phyad0.patch \
"

# --------------------------------------------------
# Kernel configuration fragment (merged into .config by kernel-yocto)
# --------------------------------------------------
SRC_URI:append:imx95-vvdn-som = " file://imx95/vvdn-imx95-som.cfg"

# Options that must be enabled in the final .config (checked after configure)
VVDN_REQUIRED_KCONFIG:imx95-vvdn-som = "CONFIG_DRM_ITE_IT62633 CONFIG_DP83867_PHY CONFIG_CAN_FLEXCAN"

# Copy the DTS into the kernel source and add it to the freescale DTB Makefile.
do_configure:append:imx95-vvdn-som() {
    DTS_NAME="${VVDN_DTS_FILE}"
    DTS_FILE="${UNPACKDIR}/${DTS_NAME}"
    DTS_DEST="${S}/arch/arm64/boot/dts/freescale"
    DTS_MAKEFILE="${DTS_DEST}/Makefile"
    DTS_ENTRY="dtb-y += ${DTS_NAME%.dts}.dtb"

    if [ ! -f "${DTS_FILE}" ]; then
        bbfatal "Missing custom DTS file: ${DTS_FILE}"
    fi

    if [ ! -d "${DTS_DEST}" ]; then
        bbfatal "Kernel DTS directory does not exist: ${DTS_DEST}"
    fi

    install -m 0644 "${DTS_FILE}" "${DTS_DEST}/${DTS_NAME}"

    if ! grep -Fqx "${DTS_ENTRY}" "${DTS_MAKEFILE}"; then
        printf '%s\n' "${DTS_ENTRY}" >> "${DTS_MAKEFILE}"
    fi

    bbnote "Installed VVDN DTS: ${DTS_NAME}"

    # Warn if a required option did not make it into .config
    for opt in ${VVDN_REQUIRED_KCONFIG}; do
        if ! grep -Eq "^${opt}=(y|m)" "${B}/.config"; then
            bbwarn "${opt} is not enabled in ${B}/.config (config fragment not merged?)"
        fi
    done
}
