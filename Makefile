PROJECTS_X86 := $(sort \
	$(patsubst src/x86/%/main.asm,%,$(shell find src/x86 -type f -name main.asm)) \
	$(patsubst src/x86/%/main.c,%,$(shell find src/x86 -type f -name main.c)))
PROJECTS_X64 := $(sort \
	$(patsubst src/x64/%/main.asm,%,$(shell find src/x64 -type f -name main.asm)) \
	$(patsubst src/x64/%/main.c,%,$(shell find src/x64 -type f -name main.c)))

TARGETS_X86 := $(addprefix x86/,$(PROJECTS_X86))
TARGETS_X64 := $(addprefix x64/,$(PROJECTS_X64))

LIBS_X86 := $(wildcard libraries/x86/*.lib)
LIBS_X64 := $(wildcard libraries/x64/*.lib)

STUB_X86 := build/pdbid.obj
STUB_X64 := build/pdbid64.obj

UTILS_X86_SRC := $(wildcard src/x86/utils/*.asm)
UTILS_X86_OBJ := $(patsubst src/x86/utils/%.asm,build/x86/utils/%.obj,$(UTILS_X86_SRC))

UTILS_X64_SRC := $(wildcard src/x64/utils/*.asm)
UTILS_X64_OBJ := $(patsubst src/x64/utils/%.asm,build/x64/utils/%.obj,$(UTILS_X64_SRC))

SDK := toolchain/winsdk
MSVC := toolchain/msvc

C_INCLUDES := \
	/I"$(MSVC)/include" \
	/I"$(SDK)/Include/ucrt" \
	/I"$(SDK)/Include/shared" \
	/I"$(SDK)/Include/um"

SDK_LIB_X86 := $(SDK)/Lib
SDK_LIB_X64 := $(SDK)/Lib

CRT_LIBS := libcmt.lib libvcruntime.lib ucrt.lib

$(STUB_X86): tools/pdbid.c
	@mkdir -p build
	clang-cl --target=i686-pc-windows-msvc /Zl -Z7 -c $< -o $@

$(STUB_X64): tools/pdbid.c
	@mkdir -p build
	clang-cl --target=x86_64-pc-windows-msvc /Zl -Z7 -c $< -o $@

all: x86 x64

x86: $(TARGETS_X86)

x64: $(TARGETS_X64)

.SECONDEXPANSION:

x86/%: $(STUB_X86) $(UTILS_X86_OBJ) $$(wildcard src/x86/$$*/*.asm src/x86/$$*/*.c)
	@mkdir -p build/x86/$*
	@set -e; \
	for src in src/x86/$*/*.asm src/x86/$*/*.c; do \
		[ -f "$$src" ] || continue; \
		base=$$(basename "$$src"); \
		name=$${base%.*}; \
		if [ "$${src##*.}" = asm ]; then \
			wine tools/ml.exe /nologo /c /coff /Cp /Zi /Zf \
				/Fo"build/x86/$*/$$name.obj" "$$src"; \
		else \
			clang-cl --target=i686-pc-windows-msvc /c /Zl /Zi /utf-8 $(C_INCLUDES) \
				/Fo"build/x86/$*/$$name.obj" "$$src"; \
		fi; \
	done
	@lld-link /nologo /machine:x86 /safeseh:no /subsystem:console /entry:main /debug \
		/ignore:4099 /libpath:"$(MSVC)/lib/x86" \
		/libpath:"$(SDK_LIB_X86)/ucrt/x86" /libpath:"$(SDK_LIB_X86)/um/x86" \
		/pdb:build/x86/$*.pdb /out:build/x86/$*.exe \
		build/x86/$*/*.obj $(STUB_X86) $(UTILS_X86_OBJ) $(LIBS_X86) \
		$(if $(wildcard src/x86/$*/main.c),$(CRT_LIBS))

x64/%: $(STUB_X64) $(UTILS_X64_OBJ) $$(wildcard src/x64/$$*/*.asm src/x64/$$*/*.c)
	@mkdir -p build/x64/$*
	@set -e; \
	for src in src/x64/$*/*.asm src/x64/$*/*.c; do \
		[ -f "$$src" ] || continue; \
		base=$$(basename "$$src"); \
		name=$${base%.*}; \
		if [ "$${src##*.}" = asm ]; then \
			wine tools/ml64.exe /nologo /c /Cp /Zi /Zf \
				/Fo"build/x64/$*/$$name.obj" "$$src"; \
		else \
			clang-cl --target=x86_64-pc-windows-msvc /c /Zl /Zi /utf-8 $(C_INCLUDES) \
				/Fo"build/x64/$*/$$name.obj" "$$src"; \
		fi; \
	done
	lld-link /nologo /machine:x64 /subsystem:console /entry:main \
		/ignore:4099 /libpath:"$(MSVC)/lib/x64" \
		/libpath:"$(SDK_LIB_X64)/ucrt/x64" /libpath:"$(SDK_LIB_X64)/um/x64" \
		/pdb:build/x64/$*.pdb /out:build/x64/$*.exe \
		build/x64/$*/*.obj $(STUB_X64) $(UTILS_X64_OBJ) $(LIBS_X64) \
		$(if $(wildcard src/x64/$*/main.c),$(CRT_LIBS))

run-x86/%: x86/%
	@echo
	@wine build/x86/$*.exe

run-x64/%: x64/%
	@echo
	@wine build/x64/$*.exe

debug-x86/%: x86/%
	@echo
	@winedbg --gdb --no-start --port 31337 build/x86/$*.exe

debug-x64/%: x64/%
	@echo
	@winedbg --gdb --no-start --port 31337 build/x64/$*.exe

build/x86/utils/%.obj: src/x86/utils/%.asm
	@mkdir -p build/x86/utils
	@wine tools/ml.exe /nologo /c /coff /Cp /Zi /Zf /Fo $@ $<

build/x64/utils/%.obj: src/x64/utils/%.asm
	@mkdir -p build/x64/utils
	@wine tools/ml.exe /nologo /c /coff /Cp /Zi /Zf /Fo $@ $<

clean:
	rm -rf build

.PHONY: all x86 x64 clean
