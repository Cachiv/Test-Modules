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

.PHONY: modules
modules: OBJECTS := $(SOURCES:%=$(OBJDIR)/%.o) $(MODULES:%=$(MODDIR)/%.pcm)
modules: $(OUTNAME)

$(OUTNAME): $(SOURCES:%=$(OBJDIR)/%.o)
$(OUTNAME): $(MODULES:%=$(MODDIR)/%.pcm)
	$(LD) $(OBJECTS) $(LDFLAGS) -o $@

$(MODDIR)/%.cppm.pcm: %.cppm
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $(MODULE_FLAGS) $< -o $@

$(OBJDIR)/%.cpp.o: %.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $(CXXFLAGS_MODULE_LOAD) -c $< -o $@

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
