ifneq ("$(findstring tinyalsa,$(IMAGE_ADDITIONS))","")
BSPFILTER += "tinyalsa"
DEV_PACKAGES += " doxygen"
endif

TINYALSA_VERSION = 2.0.0
TINYALSA_BUILD = 1

TINYALSA_GIT_REF = e43025bbf702eb7dd8edd48c1eb50530c60f1de8

TINYALSA_BUILD_DIR = /rootfs/root/source-tinyalsa

TINYALSA_BUILD_ENV = \
        CROSS_COMPILE=$(SDK_CROSS_COMPILE_PATH)/bin/$(SDK_CROSS_COMPILE_PREFIX) \
        CC=$(SDK_CROSS_COMPILE_PATH)/bin/$(SDK_CROSS_COMPILE_PREFIX)gcc \
        CXX=$(SDK_CROSS_COMPILE_PATH)/bin/$(SDK_CROSS_COMPILE_PREFIX)g++

$(BUILDDIR)/tinyalsa-prepare-stamp:
	@mkdir -p $(TINYALSA_BUILD_DIR)/
	@cd $(TINYALSA_BUILD_DIR)/ && git clone -b master $(GIT_USER_URL)/tinyalsa tinyalsa-$(TINYALSA_VERSION)
	@cd $(TINYALSA_BUILD_DIR)/tinyalsa-$(TINYALSA_VERSION)/ && git checkout $(TINYALSA_GIT_REF)
	@cd $(TINYALSA_BUILD_DIR)/tinyalsa-$(TINYALSA_VERSION)/ && \
		sed -i s/'tinyalsa ($(TINYALSA_VERSION))'/'tinyalsa ($(TINYALSA_VERSION)-$(TINYALSA_BUILD))'/g debian/changelog && \
		sed -i s/'Package: libtinyalsa$$'/'Package: libtinyalsa2'/g debian/control && \
		sed -i s/'libtinyalsa '/'libtinyalsa2 '/g debian/control && \
		sed -i s/'libtinyalsa,'/'libtinyalsa2,'/g debian/control && \
		mv debian/libtinyalsa.dirs.in debian/libtinyalsa2.dirs.in && \
		mv debian/libtinyalsa.install.in debian/libtinyalsa2.install.in && \
		echo 'ld-linux-aarch64 1 libc6 (>= 2.35)' > debian/shlibs.local && \
		echo 'libc 6 libc6 (>= 2.35)' >> debian/shlibs.local && \
		echo '' >> debian/rules && \
		echo 'override_dh_shlibdeps:' >> debian/rules && \
		echo '	dh_shlibdeps -- -l$(SDK_SYSROOT)/lib64 -l$(SDK_SYSROOT)/lib' >> debian/rules && \
		sed -i s/' -Wfatal-errors'/' -Wfatal-errors -Wno-cpp'/g examples/Makefile src/Makefile utils/Makefile && \
		echo OK
	sed -i /'flags-.append(.*--package-metadata='/d /usr/share/perl5/Dpkg/Vendor/Debian.pm
	@touch $@

$(BUILDDIR)/tinyalsa-stamp: $(BUILDDIR)/tinyalsa-prepare-stamp
	@#chroot /rootfs apt-get update || true
	@chroot /rootfs apt-get install -y debhelper doxygen # graphviz
	@#chroot /rootfs bash -c 'cd /root/source-tinyalsa/tinyalsa-$(TINYALSA_VERSION)/ && dpkg-buildpackage'
	cd /rootfs/root/source-tinyalsa/tinyalsa-$(TINYALSA_VERSION)/ && $(TINYALSA_BUILD_ENV) dpkg-buildpackage -a $(DEB_ARCH) --no-sign
	@rm -rf /rootfs/root/source-tinyalsa/tinyalsa-$(TINYALSA_VERSION)/
	@cp -p /rootfs/root/source-tinyalsa/libtinyalsa2_$(TINYALSA_VERSION)-$(TINYALSA_BUILD)_$(DEB_ARCH).deb /output/
	@cp -p /rootfs/root/source-tinyalsa/libtinyalsa-dev_$(TINYALSA_VERSION)-$(TINYALSA_BUILD)_$(DEB_ARCH).deb /output/
	@mkdir -p /rootfs/tmp/install/
	@cp -p /rootfs/root/source-tinyalsa/libtinyalsa2_$(TINYALSA_VERSION)-$(TINYALSA_BUILD)_$(DEB_ARCH).deb /rootfs/tmp/install/
	@cp -p /rootfs/root/source-tinyalsa/libtinyalsa-dev_$(TINYALSA_VERSION)-$(TINYALSA_BUILD)_$(DEB_ARCH).deb /rootfs/tmp/install/
	@[ "$(GIT_REF)" = "develop" ] || rm -rf /rootfs/root/source-tinyalsa/
	@touch $@
