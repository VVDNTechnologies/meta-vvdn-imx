# --------------------------------------------------
# i.MX95 VVDN SOM: U-Boot changes (applied ONLY when MACHINE = imx95-vvdn-som)
# --------------------------------------------------
#  0001  imx95_evk.env: fdt_addr_r/fdt_addr 0x93000000 -> 0x98000000
#        imx95_evk.h  : 8 GB LPDDR5 memory map (2 GB low + 6 GB high region)
#  vvdn-imx95-som.cfg: CONFIG_DEFAULT_FDT_FILE = VVDN SOM Linux device tree
#
# The patch edits the EVK board files, which is what UBOOT_CONFIG_BASENAME
# (imx95_19x19_evk) builds, so no separate U-Boot defconfig is needed yet.
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:imx95-vvdn-som = " \
    file://imx95/0001-imx95-evk-vvdn-som-env-fdt-addr-and-8gb-ddr-map.patch \
    file://imx95/vvdn-imx95-som.cfg \
"
