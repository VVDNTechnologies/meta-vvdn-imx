# NXP e_devcrypto patches refreshed for OpenSSL 3.5.6
#
# meta-imx (rel_imx_6.18.2_1.0.0) patches OpenSSL 3.5.4. The manifest's
# openembedded-core has OpenSSL 3.5.6, whose source is formatted with
# clang-format, so NXP's two e_devcrypto patches no longer apply. Use
# copies refreshed for 3.5.6 instead. They have different names, because
# meta-imx-bsp has a higher layer priority and its files would be found
# first. Drop this when meta-imx carries patches for 3.5.6.

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:remove = " \
    file://0001-e_devcrypto-add-func-ptr-for-init-do-ctrl.patch \
    file://0002-e_devcrypto-add-support-for-TLS1.2-algorithms-offloa.patch \
"
SRC_URI += " \
    file://0001-e_devcrypto-add-func-ptr-for-init-do-ctrl-openssl-3.5.6.patch \
    file://0002-e_devcrypto-add-support-for-TLS1.2-algorithms-offloa-openssl-3.5.6.patch \
"
