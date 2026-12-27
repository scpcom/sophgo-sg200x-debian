ifneq ("$(findstring python3-zipp,$(IMAGE_ADDITIONS))","")
BSPFILTER += "python3-zipp"
PACKAGES += " python3-markdown-it python3-mdit-py-plugins python3-platformdirs python3-pygments python3-rich python3-typing-extensions"
PACKAGES += " python3-linkify-it python3-uc-micro"
endif

PYTHON3_ZIPP_VERSION = 3.21.0
PYTHON3_ZIPP_BUILD = 1

PYTHON3_ZIPP_BASE_URL = https://files.pythonhosted.org/packages/3f/50/bad581df71744867e9468ebd0bcd6505de3b275e06f202c2cb016e3ff56f
PYTHON3_ZIPP_WHL_URL = https://files.pythonhosted.org/packages/b7/1a/7e4798e9339adc931158c9d69ecc34f5e6791489d469f5e50ec15e35f458
PYTHON3_ZIPP_WHL_FILE = zipp-$(PYTHON3_ZIPP_VERSION)-py3-none-any.whl

PYTHON3_ZIPP_DL_DIR = $(BUILDDIR)/zipp

$(BUILDDIR)/python3-zipp-prepare-stamp: $(BUILDDIR)/python3-dev-install-stamp
	@echo "$(COLOUR_GREEN)Building python3-zipp for $(BOARD)$(END_COLOUR)"
	@mkdir -p $(PYTHON3_ZIPP_DL_DIR)
	@cd $(PYTHON3_ZIPP_DL_DIR) && wget -N $(PYTHON3_ZIPP_BASE_URL)/zipp-$(PYTHON3_ZIPP_VERSION).tar.gz || wget -N $(USER_SITE_URL)/pythonhosted/zipp-$(PYTHON3_ZIPP_VERSION).tar.gz
	@cd $(PYTHON3_ZIPP_DL_DIR) && wget -N $(PYTHON3_ZIPP_WHL_URL)/$(PYTHON3_ZIPP_WHL_FILE) || wget -N $(USER_SITE_URL)/pythonhosted/$(PYTHON3_ZIPP_WHL_FILE)
	@cp -p addons/python3-zipp/zipp-$(PYTHON3_ZIPP_VERSION).sha256 $(PYTHON3_ZIPP_DL_DIR)
	@cd $(PYTHON3_ZIPP_DL_DIR) && sha256sum -c zipp-$(PYTHON3_ZIPP_VERSION).sha256
	@touch $@

$(BUILDDIR)/python3-zipp-stamp: $(BUILDDIR)/python3-zipp-prepare-stamp $(BUILDDIR)/python3-pip-install-stamp
	@mkdir -p /rootfs/tmp/install/
	@cp -p $(PYTHON3_ZIPP_DL_DIR)/$(PYTHON3_ZIPP_WHL_FILE) /rootfs/tmp/install/
	@chroot /rootfs pip install --break-system-packages /tmp/install/$(PYTHON3_ZIPP_WHL_FILE)
	@touch $@
