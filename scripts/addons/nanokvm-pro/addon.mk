ifneq ("$(findstring nanokvm-pro,$(IMAGE_ADDITIONS))","")
BSPFILTER += "nanokvm-pro"
endif

NANOKVM_PRO_BUILD_DIR = $(BUILDDIR)/nanokvm-pro/NanoKVM-Pro

NANOKVM_PRO_XDG_HOME_DIR = $(BUILDDIR)/nanokvm-pro
NANOKVM_PRO_XDG_CACHE_DIR = $(NANOKVM_PRO_XDG_HOME_DIR)/.cache
NANOKVM_PRO_XDG_CONFIG_DIR = $(NANOKVM_PRO_XDG_HOME_DIR)/.config
NANOKVM_PRO_XDG_DATA_DIR = $(NANOKVM_PRO_XDG_HOME_DIR)/.local/share

NANOKVM_PRO_PNPM_SHARE_DIR = $(NANOKVM_PRO_XDG_DATA_DIR)/pnpm

NANOKVM_PRO_GO_ENV = \
	XDG_CACHE_HOME=$(NANOKVM_PRO_XDG_CACHE_DIR) \
	XDG_CONFIG_HOME=$(NANOKVM_PRO_XDG_CONFIG_DIR) \
	XDG_DATA_HOME=$(NANOKVM_PRO_XDG_DATA_DIR) \
	$(GOLANG_TOOLCHAIN_GO_ENV)

NANOKVM_PRO_GIT_REF = 3b45b354118570fbf8257e13237ae1d793c78c39
NANOKVM_PRO_GIT_URL ?= $(GIT_USER_URL)/NanoKVM-Pro

NANOKVM_PRO_SHA256 = 04b14d3a249d9b4fb6c98f9d2ed1db31b19d1388893598fa919755395181bfa6
NANOKVM_PRO_VERSION = 1.2.16

NANOKVM_PRO_GO_VENDOR_REF = 7d3f183003101193589f02c980795647c8e45a23
NANOKVM_PRO_GO_VENDOR_URL = $(GIT_USER_URL)/nanokvm-pro-server-vendor
NANOKVM_PRO_GOMOD = server

NANOKVM_PRO_NODE_MODULES_REF = 1032b205cdf3b59f68c3a46348e90ae1cb51d012
NANOKVM_PRO_NODE_MODULES_URL = $(GIT_USER_URL)/nanokvm-pro-web-modules

NANOKVM_PRO_STABLE_URL = https://cdn.sipeed.com/nanokvm
NANOKVM_PRO_PREVIEW_URL = https://cdn.sipeed.com/nanokvm/preview
NANOKVM_PRO_BASE_URL ?= $(NANOKVM_PRO_STABLE_URL)

NANOKVM_PRO_UPDATE_URL = $(USER_SITE_URL)/nanokvm_pro
NANOKVM_PRO_ARCH_URL = $(NANOKVM_PRO_UPDATE_URL)/glibc_$(DEB_ARCH)

ifeq ($(DEB_ARCH),arm64)
NANOKVM_PRO_LIB_TARGET = aarch64-linux-gnu
else
NANOKVM_PRO_LIB_TARGET = arm-linux-gnueabihf
endif

NANOKVM_PRO_PACKAGE_DIR = $(BUILDDIR)/package/nanokvmpro-$(NANOKVM_PRO_VERSION)

NANOKVM_PRO_KVMCOMM_MODULES = f_udisp_drv.ko \
fbtft.ko \
fb_jd9853.ko \
gpio_keys.ko \
lt6911_manage.ko \
rotary_encoder.ko \
wireguard.ko

NANOKVM_PRO_KVMCOMM_PACKAGE_DIR = $(BUILDDIR)/package/kvmcomm-$(NANOKVM_PRO_VERSION)
NANOKVM_PRO_PIKVM_PACKAGE_DIR = $(BUILDDIR)/package/pikvm-$(NANOKVM_PRO_VERSION)

HOST_NODEJS_BIN_ENV = \
	XDG_CACHE_HOME=$(NANOKVM_PRO_XDG_CACHE_DIR) \
	XDG_DATA_HOME=$(NANOKVM_PRO_XDG_DATA_DIR) \
	COREPACK_HOME=$(NANOKVM_PRO_XDG_CACHE_DIR)/node/corepack \
	PNPM_HOME=$(NANOKVM_PRO_XDG_DATA_DIR)/pnpm \
	npm_config_cache=$(NANOKVM_PRO_XDG_HOME_DIR)/.npm

HOST_COREPACK = $(HOST_NODEJS_BIN_ENV) corepack
HOST_NPM = $(HOST_NODEJS_BIN_ENV) npm
HOST_PNPM = $(HOST_NODEJS_BIN_ENV) pnpm

NANOKVM_PRO_PNPM_VERSION = 10.29.3
NANOKVM_PRO_PNPM_SHA_SUM = f7315fb659932216d489e3ed4c14f47bc58ec6c6

$(BUILDDIR)/nanokvm-pro/nanokvm_pro_latest.json:
	@mkdir -p $(BUILDDIR)/nanokvm-pro
	@cd $(BUILDDIR)/nanokvm-pro ; wget -q -O nanokvm_pro_latest.json "$(NANOKVM_PRO_BASE_URL)/nanokvm_pro_latest.json?now=$(shell date +%s)" || wget -q -O nanokvm_pro_latest.json "$(NANOKVM_PRO_ARCH_URL)/nanokvm_pro_latest.json?now=$(shell date +%s)"

$(BUILDDIR)/nanokvm-pro-prepare-stamp: $(BUILDDIR)/golang-toolchain-stamp $(BUILDDIR)/npm-stamp $(BUILDDIR)/nanokvm-pro/nanokvm_pro_latest.json
	@echo "$(COLOUR_GREEN)Installing nanokvm-pro for $(BOARD)$(END_COLOUR)"
	@touch /rootfs/boot/check_resize2fs
	@touch /rootfs/boot/first_time_boot
	@touch /rootfs/boot/usb.ncm
	@mkdir -p $(BUILDDIR)/nanokvm-pro
	@$(eval NANOKVM_PRO_LATEST_SHA512=$(shell cat $(BUILDDIR)/nanokvm-pro/nanokvm_pro_latest.json | jq -c '.sha512' | cut -d '"' -f 2 | basenc -d --base64 | xxd -p | tr -d '\n'))
	@#(eval NANOKVM_PRO_LATEST_FILE=$(shell cat $(BUILDDIR)/nanokvm-pro/nanokvm_pro_latest.json | jq -c '.name' | cut -d '"' -f 2))
	@#(eval NANOKVM_PRO_VERSION=$(shell cat $(BUILDDIR)/nanokvm-pro/nanokvm_pro_latest.json | jq -c '.version' | cut -d '"' -f 2))
	@$(eval NANOKVM_PRO_LATEST_FILE=nanokvm_pro_$(NANOKVM_PRO_VERSION).tar.gz)
	@#(eval NANOKVM_PRO_PACKAGE_DIR=$(BUILDDIR)/package/nanokvmpro-$(NANOKVM_PRO_VERSION))
	@cd $(BUILDDIR)/nanokvm-pro ; wget -N "$(NANOKVM_PRO_BASE_URL)/resources/kvmadmin.tar.gz" || wget -N "$(NANOKVM_PRO_ARCH_URL)/resources/kvmadmin.tar.gz"
	@cd $(BUILDDIR)/nanokvm-pro ; wget -N "$(NANOKVM_PRO_BASE_URL)/$(NANOKVM_PRO_LATEST_FILE)" || wget -N "$(NANOKVM_PRO_PREVIEW_URL)/$(NANOKVM_PRO_LATEST_FILE)" || wget -N "$(NANOKVM_PRO_ARCH_URL)/$(NANOKVM_PRO_LATEST_FILE)"
	@if [ "`sha256sum "$(BUILDDIR)/nanokvm-pro/$(NANOKVM_PRO_LATEST_FILE)" | cut -d ' ' -f 1`" != "$(NANOKVM_PRO_SHA256)" ]; then \
		if [ "`sha512sum "$(BUILDDIR)/nanokvm-pro/$(NANOKVM_PRO_LATEST_FILE)" | cut -d ' ' -f 1`" != "$(NANOKVM_PRO_LATEST_SHA512)" ]; then \
			echo "$(NANOKVM_PRO_LATEST_FILE): checksum mismatch!" ; \
			exit 1 ; \
		else \
			echo "$(NANOKVM_PRO_LATEST_FILE): used json checksum!" ; \
		fi \
	fi
	@cd $(BUILDDIR)/nanokvm-pro ; tar xzf "$(NANOKVM_PRO_LATEST_FILE)"
	@cp -p $(BUILDDIR)/nanokvm-pro/kvmadmin.tar.gz /output/$(BOARD)-kvmadmin.tar.gz
	@touch $@

$(BUILDDIR)/nanokvm-pro-debs-stamp: $(BUILDDIR)/nanokvm-pro-prepare-stamp $(BUILDDIR)/opus-stamp $(BUILDDIR)/ttyd-stamp
	@touch $@

$(BUILDDIR)/nanokvm-pro-package-prepare-stamp: $(BUILDDIR)/nanokvm-pro-prepare-stamp $(BUILDDIR)/nanokvm-pro-debs-stamp
	@cd $(BUILDDIR)/nanokvm-pro ; dpkg-deb -R nanokvm_pro_$(NANOKVM_PRO_VERSION)/nanokvmpro_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb $(NANOKVM_PRO_PACKAGE_DIR)
	@apt-get install -y golang-go # npm
	@cd $(BUILDDIR)/nanokvm-pro && git clone $(NANOKVM_PRO_GIT_URL)
	@cd $(NANOKVM_PRO_BUILD_DIR) && git checkout $(NANOKVM_PRO_GIT_REF)
	@cd $(NANOKVM_PRO_BUILD_DIR)/$(NANOKVM_PRO_GOMOD) && git clone --depth 1 $(NANOKVM_PRO_GO_VENDOR_URL) vendor
	@cd $(NANOKVM_PRO_BUILD_DIR)/$(NANOKVM_PRO_GOMOD)/vendor && git checkout $(NANOKVM_PRO_GO_VENDOR_REF)
	@cd $(NANOKVM_PRO_BUILD_DIR)/web && git clone --depth 1 $(NANOKVM_PRO_NODE_MODULES_URL) node_modules
	@cd $(NANOKVM_PRO_BUILD_DIR)/web/node_modules && git checkout $(NANOKVM_PRO_NODE_MODULES_REF)
	@cd $(NANOKVM_PRO_BUILD_DIR)/web && sed -i 's|^storeDir: .*|storeDir: '$(NANOKVM_PRO_PNPM_SHARE_DIR)'/store/v10|g' node_modules/.modules.yaml
	@cd $(NANOKVM_PRO_BUILD_DIR)/web && sed -i 's|"storeDir": ".*"|"storeDir": "'$(NANOKVM_PRO_PNPM_SHARE_DIR)'/store/v10"|g' node_modules/.modules.yaml
	@if apt-get install -y node-corepack ; then \
		rm -rf  $(NANOKVM_PRO_BUILD_DIR)/web/node_modules/.npm/ && \
		$(HOST_COREPACK) enable pnpm && \
		mkdir -p $(NANOKVM_PRO_XDG_CACHE_DIR)/node && \
		cd $(NANOKVM_PRO_XDG_CACHE_DIR)/node && \
		mv $(NANOKVM_PRO_BUILD_DIR)/web/node_modules/corepack $(NANOKVM_PRO_XDG_CACHE_DIR)/node/ ; \
	else \
		mkdir -p $(NANOKVM_PRO_XDG_HOME_DIR) && \
		mv $(NANOKVM_PRO_BUILD_DIR)/web/node_modules/.npm $(NANOKVM_PRO_XDG_HOME_DIR)/ && \
		$(HOST_NPM) install -g --offline pnpm@$(NANOKVM_PRO_PNPM_VERSION)+sha1.$(NANOKVM_PRO_PNPM_SHA_SUM) || $(HOST_NPM) install -g pnpm@$(NANOKVM_PRO_PNPM_VERSION)+sha1.$(NANOKVM_PRO_PNPM_SHA_SUM) && \
		rm -rf  $(NANOKVM_PRO_BUILD_DIR)/web/node_modules/corepack/ ; \
	fi
	@$(foreach file, $(wildcard /configs/common/patches/nanokvm-pro/*.patch), cd $(NANOKVM_PRO_BUILD_DIR) && git apply --ignore-whitespace $(file);)
	@$(foreach file, $(wildcard /configs/chip/$(CHIP_CFG)/patches/nanokvm-pro/*.patch), cd $(NANOKVM_PRO_BUILD_DIR) && git apply --ignore-whitespace $(file);)
	@$(foreach file, $(wildcard /configs/$(BOARD_CFG)/patches/nanokvm-pro/*.patch), cd $(NANOKVM_PRO_BUILD_DIR) && git apply --ignore-whitespace $(file);)
	@sed -i 's|https://cdn.sipeed.com/nanokvm|$(NANOKVM_PRO_ARCH_URL)|g' $(NANOKVM_PRO_BUILD_DIR)/$(NANOKVM_PRO_GOMOD)/service/application/service.go
	@sed -i 's|https://cdn.sipeed.com/nanokvm|$(NANOKVM_PRO_ARCH_URL)|g' $(NANOKVM_PRO_BUILD_DIR)/$(NANOKVM_PRO_GOMOD)/service/extensions/kvmadmin/install.go
	@cd $(NANOKVM_PRO_BUILD_DIR)/support/scripts && sed -i 's|curl -sL -o libopus0.deb ".libopus_url"|cp /output/libopus0_1.3.1-0.1build2_$(DEB_ARCH).deb libopus0.deb|g' toolchain_setup.sh
	@cd $(NANOKVM_PRO_BUILD_DIR)/support/scripts && sed -i 's|curl -sL -o libopus-dev.deb ".libopus_dev_url"|cp /output/libopus-dev_1.3.1-0.1build2_$(DEB_ARCH).deb libopus-dev.deb|g' toolchain_setup.sh
	@sed -i s/'local arch="arm64"'/'local arch="$(GOLANG_TARGET_ARCH)"'/g $(NANOKVM_PRO_BUILD_DIR)/server/build.sh
	@# use cross-compile toolchain
	@sed -i 's|curl -.L -o ".temp_file" ".url"|true|g' $(NANOKVM_PRO_BUILD_DIR)/support/scripts/toolchain_setup.sh
	@sed -i 's|.. ".computed_sha256" != ".sha256" ..|! true|g' $(NANOKVM_PRO_BUILD_DIR)/support/scripts/toolchain_setup.sh
	@sed -i 's|tar -xJf ".temp_file" -C ".target_dir" --strip-components=1|true|g' $(NANOKVM_PRO_BUILD_DIR)/support/scripts/toolchain_setup.sh
	@sed -i 's|validate_toolchain ".target_dir"|true|g' $(NANOKVM_PRO_BUILD_DIR)/support/scripts/toolchain_setup.sh
	@sed -i /'sha256sum ".temp_file"'/d $(NANOKVM_PRO_BUILD_DIR)/support/scripts/toolchain_setup.sh
	@sed -i 's|$${toolchain_dir}/aarch64-none-linux-gnu/libc|$(SDK_SYSROOT)|g' $(NANOKVM_PRO_BUILD_DIR)/server/build.sh
	@sed -i 's|aarch64-none-linux-gnu-|$(SDK_CROSS_COMPILE_PREFIX)|g' $(NANOKVM_PRO_BUILD_DIR)/support/scripts/config.ini
	@sed -i 's|$${target_dir}/aarch64-none-linux-gnu/libc|$(SDK_SYSROOT)|g' $(NANOKVM_PRO_BUILD_DIR)/support/scripts/toolchain_setup.sh
	@sed -i 's|="$${target_dir}/|="$(SDK_CROSS_COMPILE_PATH)/|g' $(NANOKVM_PRO_BUILD_DIR)/support/scripts/toolchain_setup.sh
	@sed -i s/arm64/$(DEB_ARCH)/g $(NANOKVM_PRO_BUILD_DIR)/support/scripts/config.ini
	@sed -i s/aarch64-linux-gnu/$(NANOKVM_PRO_LIB_TARGET)/g $(NANOKVM_PRO_BUILD_DIR)/support/scripts/toolchain_setup.sh
	@sed -i s/'_arm64.deb'/'_$(DEB_ARCH).deb'/g $(NANOKVM_PRO_BUILD_DIR)/server/service/application/update.go
	@[ "$(DEB_ARCH)" = "arm64" ] || sed -i s/ARM64/$(ARCH_NAME)/g $(NANOKVM_PRO_BUILD_DIR)/server/build.sh
	@[ "$(DEB_ARCH)" = "arm64" ] || sed -i s/ARM64/$(ARCH_NAME)/g $(NANOKVM_PRO_BUILD_DIR)/support/scripts/toolchain_setup.sh
	@touch $@

$(BUILDDIR)/nanokvm-pro-package-stamp: $(BUILDDIR)/nanokvm-pro-package-prepare-stamp $(BUILDDIR)/pikvm-stamp
	@$(eval NKRELEASE=$(shell cd $(NANOKVM_PRO_BUILD_DIR) && git log -1 --format="%at" | xargs -I{} date -d @{} +-%Y%m%d-${KERNELREV}))
	@cd $(NANOKVM_PRO_BUILD_DIR)/support/scripts ; ./toolchain_setup.sh
	@cd $(NANOKVM_PRO_BUILD_DIR)/server/ ; $(NANOKVM_PRO_GO_ENV) ./build.sh
	@cd $(NANOKVM_PRO_BUILD_DIR)/web/ ; $(HOST_PNPM) install -r --offline
	@cd $(NANOKVM_PRO_BUILD_DIR)/web/ ; $(HOST_PNPM) build
	@cp -p $(NANOKVM_PRO_BUILD_DIR)/server/NanoKVM-Server $(NANOKVM_PRO_PACKAGE_DIR)/kvmapp/server/
	@if [ "$(DEB_DISTRO)" != "jammy" -a -e $(PIKVM_BUILD_DIR)/out ]; then \
		for f in $(NANOKVM_PRO_PACKAGE_DIR)/kvmapp/server/dl_lib/libkvm.so.0.*.* ; do \
			[ ! -e "$${f}-sipeed" ] || continue ; \
			mv "$${f}" "$${f}-sipeed" ; \
		done && \
		rsync -avpPxH $(PIKVM_BUILD_DIR)/out/usr/lib/ustreamer/kvm_vision/libkvm.so* $(NANOKVM_PRO_PACKAGE_DIR)/kvmapp/server/dl_lib/ ; \
	fi
	@rm -rf $(NANOKVM_PRO_PACKAGE_DIR)/kvmapp/server/web/
	@mkdir $(NANOKVM_PRO_PACKAGE_DIR)/kvmapp/server/web/
	@cp -r $(NANOKVM_PRO_BUILD_DIR)/web/dist/* $(NANOKVM_PRO_PACKAGE_DIR)/kvmapp/server/web/
	@sed -i 's/^Version: .*/Version: $(NANOKVM_PRO_VERSION)$(NKRELEASE)/' $(NANOKVM_PRO_PACKAGE_DIR)/DEBIAN/control
	@cd $(BUILDDIR)/nanokvm-pro ; rm -f nanokvm_pro_$(NANOKVM_PRO_VERSION)/nanokvmpro_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb
	@cd $(BUILDDIR)/package/ && dpkg-deb --build nanokvmpro-$(NANOKVM_PRO_VERSION) nanokvmpro_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb
	@cp $(BUILDDIR)/package/nanokvmpro_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb /output/
	@mkdir -p /rootfs/tmp/install/
	@cp /output/nanokvmpro_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb /rootfs/tmp/install/
	@touch $@

$(BUILDDIR)/nanokvm-pro-kvmcomm-stamp: $(BUILDDIR)/nanokvm-pro-prepare-stamp $(BUILDDIR)/pikvm-stamp
	@$(eval BSPRELEASE=$(shell cd $(BUILDDIR)/bsp && git log -1 --format="%at" | xargs -I{} date -d @{} +-%Y%m%d-${KERNELREV}))
	@cd $(BUILDDIR)/nanokvm-pro ; dpkg-deb -R nanokvm_pro_$(NANOKVM_PRO_VERSION)/kvmcomm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)
	@for f in $(NANOKVM_PRO_KVMCOMM_MODULES) ; do \
		cp -p $(BSP_INSTALL_DIR)/ko/$$f $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/ko/ ; \
	done
	@if [ "$(DEB_DISTRO)" != "jammy" -a -e $(PIKVM_BUILD_DIR)/out ]; then \
		if [ ! -e $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/vin/kvm_vin-sipeed ]; then \
			mv $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/vin/kvm_vin $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/vin/kvm_vin-sipeed ; \
		fi && \
		rsync -avpPxH $(PIKVM_BUILD_DIR)/out/usr/lib/ustreamer/kvm_vision/kvm_vin $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/vin/ ; \
	fi
	@sed -i 's|https://cdn.sipeed.com/nanokvm|$(NANOKVM_PRO_ARCH_URL)|g' $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/scripts/firmware_update.sh
	@sed -i 's|https://cdn.sipeed.com/nanokvm|$(NANOKVM_PRO_ARCH_URL)|g' $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/scripts/reset_to_default.sh
	@sed -i 's/^Version: .*/Version: $(NANOKVM_PRO_VERSION)$(BSPRELEASE)/' $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/DEBIAN/control
	@cd $(BUILDDIR)/nanokvm-pro ; rm -f nanokvm_pro_$(NANOKVM_PRO_VERSION)/kvmcomm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb
	@cd $(BUILDDIR)/package/ && dpkg-deb --build kvmcomm-$(NANOKVM_PRO_VERSION) kvmcomm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb
	@cp $(BUILDDIR)/package/kvmcomm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb /output/
	@mkdir -p /rootfs/tmp/install/
	@cp /output/kvmcomm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb /rootfs/tmp/install/
	@touch $@

$(BUILDDIR)/nanokvm-pro-firmware-stamp: $(BUILDDIR)/aic8800-firmware-stamp $(BUILDDIR)/nanokvm-pro-kvmcomm-stamp
	@$(eval NANOKVM_PRO_FIRMWARE_VERSION=$(shell grep 'REQUIRED_FIRMWARE_VERSION=".*"' $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/scripts/kvmcomm.sh | cut -d '=' -f 2- | cut -d '"' -f 2 | sed s/'^v'/''/g))
	@$(eval NANOKVM_PRO_FIRMWARE_FILE=$(CHIP_VENDOR)_firmware_v$(NANOKVM_PRO_FIRMWARE_VERSION).tar.xz)
	@$(eval NANOKVM_PRO_FIRMWARE_PACKAGE_DIR=$(BUILDDIR)/nanokvm-pro/axera_firmware_v$(NANOKVM_PRO_FIRMWARE_VERSION))
	@mkdir -p $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)
	@cp -p $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/scripts/firmware_update.sh $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/
	@mkdir -p $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/firmware/
	@cp $(BSP_INSTALL_DIR)/uboot.bin $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/firmware/u-boot_signed.bin
	@for f in $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/firmware/AX630C_$(UBOOT_BOARD)_signed.dtb ; do \
		cp $(BSP_INSTALL_DIR)/dtb.img $$f ; \
	done
	@cp $(BSP_INSTALL_DIR)/kernel.img $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/firmware/boot_signed.bin
	@mkdir -p $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/overlay/opt/firmware/
	@cp -a $(AIC8800_PACKAGE_DIR)$(AIC8800_TARGET_DIR)/* $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/overlay/opt/firmware/
	@mkdir -p $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/overlay/soc/ko/
	@cp -p $(BSP_INSTALL_DIR)/ko/aic8800_*.ko $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/overlay/soc/ko/
	@mkdir -p $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/overlay/boot/
	@cp /configs/$(BOARD_CFG)/boot/configs $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/overlay/boot/
	sed -i s/'^maix_memory_cmm=.*'/'maix_memory_cmm=$(ION_SIZE)'/g $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/overlay/boot/configs
	@echo "nanokvm-pro-$$(date +%Y-%m-%d)-v$(NANOKVM_PRO_FIRMWARE_VERSION)" > $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR)/overlay/boot/ver
	@cd $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR) && $(NANOKVM_PRO_KVMCOMM_PACKAGE_DIR)/kvmcomm/scripts/firmware_update.sh gen_b2sum
	@cd $(NANOKVM_PRO_FIRMWARE_PACKAGE_DIR) && tar cJf /output/"$(BOARD)-$(NANOKVM_PRO_FIRMWARE_FILE)" *
	@touch $@

$(BUILDDIR)/nanokvm-pro-pikvm-stamp: $(BUILDDIR)/nanokvm-pro-prepare-stamp $(BUILDDIR)/pikvm-stamp
	@$(eval USRELEASE=$(shell cd $(PIKVM_BUILD_DIR)/ustreamer && git log -1 --format="%at" | xargs -I{} date -d @{} +-%Y%m%d-${KERNELREV}))
	@$(eval PYVERSION=$(shell chroot /rootfs python3 --version | cut -d ' ' -f 2 | cut -d '.' -f 1-2))
	@cd $(BUILDDIR)/nanokvm-pro ; dpkg-deb -R nanokvm_pro_$(NANOKVM_PRO_VERSION)/pikvm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb $(NANOKVM_PRO_PIKVM_PACKAGE_DIR)
	@mkdir -p $(NANOKVM_PRO_PIKVM_PACKAGE_DIR)/usr/local/include/
	@cd $(NANOKVM_PRO_PIKVM_PACKAGE_DIR) && [ ! -e usr/include/gpiod.h ] || mv usr/include/gpiod.h usr/local/include/
	@if [ -e $(PIKVM_BUILD_DIR)/out ]; then \
		[ "$(DEB_DISTRO)" != "jammy" ] || cd $(PIKVM_BUILD_DIR) && \
			rm -f out/usr/bin/ustreamer ; \
		cd $(NANOKVM_PRO_PIKVM_PACKAGE_DIR) && \
		if [ -e usr/bin/ustreamer-ax ]; then \
			cp -p usr/bin/ustreamer-ax usr/bin/ustreamer ; \
		else \
			cp -p usr/bin/ustreamer usr/bin/ustreamer-ax ; \
		fi && \
		mkdir -p etc/kvmd/depends && \
		mkdir -p etc/kvmd.backup && \
		mv etc/kvmd/depends etc/kvmd.backup/ && \
		rm -rf etc/janus/ && \
		rm -rf etc/kvmd/ && \
		rm -rf etc/sudoers.d/ && \
		rm -rf usr/include/ && \
		rm -f usr/bin/gpio* && \
		rm -f usr/bin/janus* && \
		rm -f usr/bin/kvmd* && \
		rm -f usr/bin/nanokvm* && \
		rm -f usr/bin/ustreamer-dump && \
		rm -f usr/bin/ustreamer-v4p && \
		rm -f usr/bin/vcgen* && \
		rm -rf usr/lib/ && \
		rm -rf usr/share/ && \
		rm -rf usr/local/include/ && \
		rm -rf usr/local/lib/ && \
		rm -rf usr/local/share/ && \
		rm -rf var/lib/ && \
		mv etc/kvmd.backup etc/kvmd && \
		rsync -avpPxH $(PIKVM_BUILD_DIR)/out/ ./ && \
		rm -f usr/local/bin/ustreamer* && \
		rsync -avpPxH usr/bin/ustreamer* usr/local/bin/ && \
		echo $(NANOKVM_PRO_VERSION) > etc/kvmd/version ; \
	fi
	@sed -i 's|set -euo pipefail|PATH=/usr/local/sbin:/usr/local/bin:$$PATH\nset -euo pipefail|g' $(NANOKVM_PRO_PIKVM_PACKAGE_DIR)/DEBIAN/preinst
	@sed -i 's|set -euo pipefail|PATH=/usr/local/sbin:/usr/local/bin:$$PATH\nset -euo pipefail|g' $(NANOKVM_PRO_PIKVM_PACKAGE_DIR)/DEBIAN/postinst
	@sed -i 's| == (3, 13)| == ($(shell echo $(PYVERSION) | sed s/'\.'/', '/g))|g' $(NANOKVM_PRO_PIKVM_PACKAGE_DIR)/DEBIAN/preinst
	@sed -i 's|Python 3\.13|Python $(PYVERSION)|g' $(NANOKVM_PRO_PIKVM_PACKAGE_DIR)/DEBIAN/preinst
	@sed -i 's|python3\.13|python$(PYVERSION)|g' $(NANOKVM_PRO_PIKVM_PACKAGE_DIR)/DEBIAN/preinst
	@sed -i 's|python3\.13|python$(PYVERSION)|g' $(NANOKVM_PRO_PIKVM_PACKAGE_DIR)/DEBIAN/postinst
	@sed -i 's/^Version: .*/Version: $(NANOKVM_PRO_VERSION)$(USRELEASE)/' $(NANOKVM_PRO_PIKVM_PACKAGE_DIR)/DEBIAN/control
	@cd $(BUILDDIR)/nanokvm-pro ; rm -f nanokvm_pro_$(NANOKVM_PRO_VERSION)/pikvm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb
	@cd $(BUILDDIR)/package/ && dpkg-deb --build pikvm-$(NANOKVM_PRO_VERSION) pikvm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb
	@cp $(BUILDDIR)/package/pikvm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb /output/
	@mkdir -p /rootfs/tmp/install/
	@cp /output/pikvm_$(NANOKVM_PRO_VERSION)_$(DEB_ARCH).deb /rootfs/tmp/install/
	@touch $@

$(BUILDDIR)/nanokvm-pro-stamp: $(BUILDDIR)/nanokvm-pro-package-stamp $(BUILDDIR)/nanokvm-pro-firmware-stamp $(BUILDDIR)/nanokvm-pro-pikvm-stamp
	@[ "$(GIT_REF)" = "develop" ] || rm -rf $(PIKVM_BUILD_DIR)
	@mkdir -pv /rootfs/boot/
	@echo kvm > /rootfs/boot/hostname.prefix
	@touch $@
