FONT_NAME = PKRacha
FAMILIES = Regular Italic Bold
SOURCE_DIR = sources
ROMAN_GLYPHS_FILE = $(SOURCE_DIR)/$(FONT_NAME).glyphspackage
ITALIC_GLYPHS_FILE = $(SOURCE_DIR)/$(FONT_NAME)-Italic.glyphspackage
OUTPUT_DIR = fonts
WOFF2_DIR = woff2
WOFF2_COMMIT = 7b67e12355fe7da148db5c19d4261f0a498a9537
SCRIPTS_DIR = scripts
ZIP_VERSION ?= dev
ZIP_DIR = dist
ZIP_NAME = $(FONT_NAME)_$(ZIP_VERSION)
ZIP_FILE = $(ZIP_DIR)/$(ZIP_NAME).zip

setup:
	uv sync --locked
	if [ ! -e $(WOFF2_DIR) ]; then $(MAKE) setup-woff2; fi

setup-woff2:
	git clone --recursive https://github.com/google/woff2.git $(WOFF2_DIR)
	git -C $(WOFF2_DIR) checkout $(WOFF2_COMMIT)
	git -C $(WOFF2_DIR) submodule update --init --recursive
	cd $(WOFF2_DIR) && make clean all

.PHONY: build
build:
	$(MAKE) clean
	$(MAKE) compile-roman compile-italic
	uv run python $(SCRIPTS_DIR)/add_stat.py \
		$(OUTPUT_DIR)/$(FONT_NAME)-Regular.ttf \
		$(OUTPUT_DIR)/$(FONT_NAME)-Bold.ttf \
		$(OUTPUT_DIR)/$(FONT_NAME)-Italic.ttf \
		$(OUTPUT_DIR)/$(FONT_NAME)-Regular.otf \
		$(OUTPUT_DIR)/$(FONT_NAME)-Bold.otf \
		$(OUTPUT_DIR)/$(FONT_NAME)-Italic.otf
	$(MAKE) compile-woff2
	uv run python $(SCRIPTS_DIR)/remove_calt.py $(OUTPUT_DIR) -o $(OUTPUT_DIR)/No-Ligatures
	$(MAKE) compile-woff2-nl

compile-roman: $(ROMAN_GLYPHS_FILE)
	uv run fontmake -a -g $(ROMAN_GLYPHS_FILE) -i --output-dir $(OUTPUT_DIR)

compile-italic: $(ITALIC_GLYPHS_FILE)
	uv run fontmake -a -g $(ITALIC_GLYPHS_FILE) --output-dir $(OUTPUT_DIR)

compile-woff2:
	@for family in $(FAMILIES); do \
		./woff2/woff2_compress $(OUTPUT_DIR)/$(FONT_NAME)-$$family.ttf; \
	done

compile-woff2-nl:
	@for family in $(FAMILIES); do \
		./woff2/woff2_compress $(OUTPUT_DIR)/No-Ligatures/$(FONT_NAME)-$$family-NL.ttf; \
	done

.PHONY: clean
clean:
	if [ -e $(OUTPUT_DIR) ]; then rm -rf $(OUTPUT_DIR); fi

install-otf: $(OUTPUT_DIR)
	@for family in $(FAMILIES); do \
		cp $(OUTPUT_DIR)/$(FONT_NAME)-$$family.otf $(HOME)/Library/Fonts; \
	done

.PHONY: install
install:
	$(MAKE) build && $(MAKE) install-otf


.PHONY: test
test:
	uv run fontbakery check-universal $(OUTPUT_DIR)/$(FONT_NAME)-*.ttf
	uv run fontbakery check-universal $(OUTPUT_DIR)/No-Ligatures/*.ttf
	uv run python $(SCRIPTS_DIR)/validate_fonts.py

.PHONY: zip zip-clean
zip: zip-clean
	mkdir -p "$(ZIP_DIR)"
	COPYFILE_DISABLE=1 zip -r "$(ZIP_FILE)" "$(OUTPUT_DIR)" LICENSE \
		-x '*.DS_Store' -x '__MACOSX/*' -x '*/._*' -x '._*'
	unzip -l "$(ZIP_FILE)"

zip-clean:
	rm -rf "$(ZIP_DIR)"
