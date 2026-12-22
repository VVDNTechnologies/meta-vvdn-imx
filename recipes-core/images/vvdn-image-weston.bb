SUMMARY = "VVDN i.MX SOM image with the Weston desktop"
DESCRIPTION = "Weston (Wayland) desktop image for the VVDN i.MX SOMs, with \
Xwayland for X11 applications and a terminal. Based on core-image-weston \
from openembedded-core, without the GTK+ 3 demo application."

LICENSE = "MIT"

inherit core-image features_check

REQUIRED_DISTRO_FEATURES = "wayland"

IMAGE_FEATURES += " \
    splash \
    package-management \
    ssh-server-dropbear \
    hwcodecs \
    weston \
"

# Xwayland and a terminal, as in core-image-weston
CORE_IMAGE_BASE_INSTALL += " \
    ${@bb.utils.contains('DISTRO_FEATURES', 'x11', 'weston-xwayland matchbox-terminal', '', d)} \
"

# VVDN applications and tools for the SOM go here
IMAGE_INSTALL += " \
"
