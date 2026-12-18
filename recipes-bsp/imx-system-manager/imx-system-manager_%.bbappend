# VVDN i.MX95 SOM: System Manager resource / SCMI permission changes.
# Applied ONLY when MACHINE = imx95-vvdn-som, other machines (imx94/imx93) are untouched.
#
# The patch edits configs/mx95evk* in place (LPUART3, CAN_FD1 and GPIO_IO14/15 are
# handed to the Linux LM, M7 no longer owns them; BCTRL/TRDC/test config adjusted),
# so the "mx95evk" system-manager config must be the one being built.

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:imx95-vvdn-som = " \
    file://imx95/0001-mx95evk-vvdn-som-resource-and-scmi-config.patch \
"

python () {
    if d.getVar('MACHINE') == 'imx95-vvdn-som':
        cfg = (d.getVar('SYSTEM_MANAGER_CONFIG') or '').split()
        if 'mx95evk' not in cfg:
            bb.warn("imx95-vvdn-som: SYSTEM_MANAGER_CONFIG='%s' but the VVDN patch modifies "
                    "configs/mx95evk; the patch will have no effect on this build." % ' '.join(cfg))
}
