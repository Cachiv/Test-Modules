OUTDIR = build
OBJDIR = $(OUTDIR)/objects
MODDIR = $(OUTDIR)/modules
SOURCES = main.cpp
MODULES = example_module.cppm
CXXFLAGS = -Wall -Wextra -std=c++20
# Module addition
CXXFLAGS_MODULE_LOAD =
MODULE_FLAGS =
LDFLAGS =
OUTFILENAME = cvModules
CXX = g++
CC = gcc
LD = g++

# Linux / MSVC
MODEXT = pcm
OBJNAME_FLAG = -o 
OUTNAME_FLAG = -o 
COMPILEONLY_FLAG = -c

OUTNAME = $(OUTDIR)/$(OUTFILENAME)

.PHONY: gcc
gcc: CXXFLAGS += -fmodules-ts
gcc: MODULE_FLAGS += -c -x c++
gcc: modules

.PHONY: run
run: modules
	cd $(OUTDIR); ./$(OUTFILENAME)

.PHONY: clang
clang: CXX = clang++
clang: CC = clang
clang: LD = clang++
clang: MODULE_FLAGS += --precompile -x c++-module
clang: CXXFLAGS_MODULE_LOAD += -fmodule-file=example_module=$(MODDIR)/example_module.cppm.pcm
clang: run

.PHONY: msvc
msvc: CXX = cl
msvc: CC = cl
msvc: LD = cl
msvc: CXXFLAGS = /EHsc /std:c++20
msvc: MODULE_FLAGS = /interface /TP
msvc: CXXFLAGS_MODULE_LOAD = /reference example_module=example_module.ifc
msvc: MODEXT = ifc
msvc: OBJNAME_FLAG = /Fo
msvc: OUTNAME_FLAG = /Fe
msvc: COMPILEONLY_FLAG = /c
msvc: run

.PHONY: modules
modules: OBJECTS := $(SOURCES:%=$(OBJDIR)/%.o) $(MODULES:%=$(MODDIR)/%.$(MODEXT))
modules: $(OUTNAME)

$(OUTNAME): $(SOURCES:%=$(OBJDIR)/%.o)
$(OUTNAME): $(MODULES:%=$(MODDIR)/%.$(MODEXT))
	$(LD) $(OBJECTS) $(LDFLAGS) $(OUTNAME_FLAG)$@

$(MODDIR)/%.cppm.$(MODEXT): %.cppm
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $(MODULE_FLAGS) $< $(OBJNAME_FLAG)$@

$(OBJDIR)/%.cpp.o: %.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $(CXXFLAGS_MODULE_LOAD) $(COMPILEONLY_FLAG) $< $(OBJNAME_FLAG)$@

.PHONY: init
init:
	mkdir -p $(OUTDIR)
	mkdir -p $(OBJDIR)
	mkdir -p $(MODDIR)

.PHONY: clean
clean:
	rm -rf $(OUTDIR)
	rm -rf gcm.cache

.PHONY: refresh
refresh: clean init
