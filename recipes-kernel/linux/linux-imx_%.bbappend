# i.MX95 VVDN SOM kernel changes (applied ONLY when MACHINE = imx95-vvdn-som)

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# --------------------------------------------------
# VVDN SOM device tree
# --------------------------------------------------
# The DTB to build is set by KERNEL_DEVICETREE in conf/machine/imx95-vvdn-som.conf.

VVDN_DTS_FILE:imx95-vvdn-som = "imx95-vvdn-smarc-som.dts"

SRC_URI:append:imx95-vvdn-som = " file://imx95-vvdn-smarc-som.dts"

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
}
