PROJECTS_X86 := $(patsubst src/x86/%/main.asm,%,$(shell find src/x86 -type f -name main.asm))
PROJECTS_X64 := $(patsubst src/x64/%/main.asm,%,$(shell find src/x64 -type f -name main.asm))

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

$(STUB_X86): tools/pdbid.c
	@mkdir -p build
	clang-cl --target=i686-pc-windows-msvc /Zl -Z7 -c $< -o $@

$(STUB_X64): tools/pdbid.c
	@mkdir -p build
	clang-cl --target=x86_64-pc-windows-msvc /Zl -Z7 -c $< -o $@

all: x86 x64

x86: $(TARGETS_X86)

x64: $(TARGETS_X64)

x86/%: $(STUB_X86) $(UTILS_X86_OBJ)
	@mkdir -p build/x86/$*
	@wine tools/ml.exe /nologo /c /coff /Cp /Zi /Zf /Fo build/x86/$*.obj src/x86/$*/main.asm
	@lld-link /nologo /machine:x86 /safeseh:no /subsystem:console /entry:main /debug \
		/ignore:4099 /pdb:build/x86/$*.pdb /out:build/x86/$*.exe build/x86/$*.obj $(STUB_X86) $(UTILS_X86_OBJ) $(LIBS_X86)

x64/%: $(STUB_X64) $(UTILS_X64_OBJ)
	@mkdir -p build/x64/$*
	@wine tools/ml64.exe /nologo /c /Cp /Zi /Zf /Fo build/x64/$*.obj src/x64/$*/main.asm
	@lld-link /nologo /machine:x64 /subsystem:console /entry:main /debug \
		/ignore:4099 /pdb:build/x64/$*.pdb /out:build/x64/$*.exe build/x64/$*.obj $(STUB_X64) $(UTILS_X86_OBJ) $(LIBS_X64)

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
