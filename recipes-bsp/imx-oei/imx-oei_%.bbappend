# VVDN i.MX95 SOM: OEI (DDR init) customisations.
# Applied ONLY when MACHINE = imx95-vvdn-som, other machines (imx94/imx93) are untouched.
#
#  0001  debug UART: LPUART2 -> LPUART1, default DDR_CONFIG -> VVDN timing
#  0002  adds boards/mx95lp5/ddr/VVDN_IMX95_RAYSON_8GB_6400_timing.c
#        (RS2G32LO5D4FDB-23BT, 6400 MT/s, DDR PHY FW2024.09-SP2)
#
# The DDR timing selected at build time is OEI_DDR_CONFIG / OEI_DDR_CONFIG_ECC,
# set in conf/machine/imx95-vvdn-som.conf.

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:imx95-vvdn-som = " \
    file://imx95/0001-mx95lp5-debug-uart-lpuart1-and-vvdn-ddr-config.patch \
    file://imx95/0002-mx95lp5-add-vvdn-rayson-8gb-6400-lpddr5-timing.patch \
"
