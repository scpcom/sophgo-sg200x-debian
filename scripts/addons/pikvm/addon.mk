ifneq ("$(findstring pikvm,$(IMAGE_ADDITIONS))","")
BSPFILTER += "pikvm"
endif

PIKVM_PACKAGES_GIT_REF = ed41449574e1ac28ef5a36530bc5f9e789072940
PIKVM_JANUS_GATEWAY_GIT_REF = 72d51c17b61933af9760fd6ed754626a8c91ec8d
PIKVM_USTREAMER_GIT_REF = 70aad35176f039f448c08cdc554255b3a0eb2e3c
PIKVM_KVMD_GIT_REF = 5c0084cead65b22ba9e76c749f7a00facb0ea75d

PIKVM_DEPENDS = $(BUILDDIR)/nanokvm-pro-package-prepare-stamp $(BUILDDIR)/python3-dev-install-stamp

ifneq ("$(findstring libgpiod,$(IMAGE_ADDITIONS))","")
PIKVM_DEPENDS += $(BUILDDIR)/libgpiod-stamp
endif
ifneq ("$(findstring libgpiod,$(IMAGE_ADDITIONS))$(findstring maixcam2-python3,$(IMAGE_ADDITIONS))","")
PIKVM_DEPENDS += $(BUILDDIR)/python3-gpiod-stamp
endif

PIKVM_BUILD_DIR = /rootfs/root/pikvm

$(BUILDDIR)/pikvm-prepare-clone-stamp:
	@echo "$(COLOUR_GREEN)Cloning pikvm for $(BOARD)$(END_COLOUR)"
	@mkdir -p $(PIKVM_BUILD_DIR)/
	@cd $(PIKVM_BUILD_DIR)/ && git clone -b nanokvmpro $(GIT_USER_URL)/pikvm-packages
	@cd $(PIKVM_BUILD_DIR)/ && git clone -b nanokvmpro $(GIT_USER_URL)/janus-gateway
	@cd $(PIKVM_BUILD_DIR)/ && git clone -b ax_video $(GIT_USER_URL)/ustreamer
	@cd $(PIKVM_BUILD_DIR)/ && git clone -b nanokvmpro $(GIT_USER_URL)/kvmd
	@cd $(PIKVM_BUILD_DIR)/pikvm-packages/ && git checkout $(PIKVM_PACKAGES_GIT_REF)
	@cd $(PIKVM_BUILD_DIR)/janus-gateway/ && git checkout $(PIKVM_JANUS_GATEWAY_GIT_REF)
	@cd $(PIKVM_BUILD_DIR)/ustreamer/ && git checkout $(PIKVM_USTREAMER_GIT_REF)
	@cd $(PIKVM_BUILD_DIR)/kvmd/ && git checkout $(PIKVM_KVMD_GIT_REF)
	@cp -a addons/pikvm/*-build.sh $(PIKVM_BUILD_DIR)/
	@touch $@

$(BUILDDIR)/pikvm-prepare-stamp: $(BUILDDIR)/middleware-package-stamp $(BUILDDIR)/tinyalsa-stamp $(BUILDDIR)/pikvm-prepare-clone-stamp
	@echo "$(COLOUR_GREEN)Preparing pikvm for $(BOARD)$(END_COLOUR)"
	@mkdir -p /rootfs/tmp/install/
	@cp /output/$(CHIP_VENDOR)-middleware-$(BOARD)_*.deb /rootfs/tmp/install/
	@chroot /rootfs bash -c 'dpkg -i /tmp/install/$(CHIP_VENDOR)-middleware-$(BOARD)_*.deb'
	@cp /output/$(CHIP_VENDOR)-middleware-dev-$(BOARD)_*.deb /rootfs/tmp/install/
	@chroot /rootfs bash -c 'dpkg -i /tmp/install/$(CHIP_VENDOR)-middleware-dev-$(BOARD)_*.deb'
	@[ "$(findstring tinyalsa,$(IMAGE_ADDITIONS))" = "" ] || chroot /rootfs bash -c 'dpkg -i /tmp/install/libtinyalsa2_$(TINYALSA_VERSION)-$(TINYALSA_BUILD)_$(DEB_ARCH).deb'
	@[ "$(findstring tinyalsa,$(IMAGE_ADDITIONS))" = "" ] || chroot /rootfs bash -c 'dpkg -i /tmp/install/libtinyalsa-dev_$(TINYALSA_VERSION)-$(TINYALSA_BUILD)_$(DEB_ARCH).deb'
	@touch $@

$(BUILDDIR)/pikvm-prepare-gpiod-stamp: $(BUILDDIR)/pikvm-prepare-stamp
	@echo "$(COLOUR_GREEN)Preparing pikvm gpiod for $(BOARD)$(END_COLOUR)"
	@chroot /rootfs mount proc -t proc /proc
	@[ "$(findstring libgpiod,$(IMAGE_ADDITIONS))" = "" ] || chroot /rootfs bash -c 'dpkg -i /tmp/install/libgpiod3_$(LIBGPIOD_VERSION)-$(LIBGPIOD_BUILD)_$(DEB_ARCH).deb'
	@[ "$(findstring libgpiod,$(IMAGE_ADDITIONS))" = "" ] || chroot /rootfs bash -c 'dpkg -i /tmp/install/libgpiod-dev_$(LIBGPIOD_VERSION)-$(LIBGPIOD_BUILD)_$(DEB_ARCH).deb'
	@[ "$(findstring libgpiod,$(IMAGE_ADDITIONS))" = "" ] || chroot /rootfs bash -c 'dpkg -i /tmp/install/gpiod_$(LIBGPIOD_VERSION)-$(LIBGPIOD_BUILD)_$(DEB_ARCH).deb'
	@chroot /rootfs apt-get install -y libgpiod-dev
	@umount /rootfs/proc || true
	@touch $@

$(BUILDDIR)/pikvm-stamp: $(PIKVM_DEPENDS) $(BUILDDIR)/pikvm-prepare-stamp $(BUILDDIR)/pikvm-prepare-gpiod-stamp
	@echo "$(COLOUR_GREEN)Building pikvm for $(BOARD)$(END_COLOUR)"
	@#chroot /rootfs apt-get update || true
	@chroot /rootfs mount proc -t proc /proc
	@mkdir -pv /rootfs/kvmapp/server/dl_lib/
	@#rsync -avpPxH $(NANOKVM_PRO_PACKAGE_DIR)/kvmapp/server/dl_lib/ /rootfs/kvmapp/server/dl_lib/
	@chroot /rootfs bash -c 'cd /root/pikvm/ && DEB_ARCH=$(DEB_ARCH) bash -e pikvm-build.sh'
	@umount /rootfs/proc || true
	@rm -rf $(PIKVM_BUILD_DIR)/janus-gateway/
	@rm -rf $(PIKVM_BUILD_DIR)/ustreamer/*/build $(PIKVM_BUILD_DIR)/ustreamer/out
	@rm -rf $(PIKVM_BUILD_DIR)/kvmd/
	@#rm -rf $(PIKVM_BUILD_DIR)/pikvm-packages/
	@touch $@
