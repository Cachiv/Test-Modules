# Cachiv Modules Test

This test repository is intended to show how to use C++ modules (for Clang and GCC, Linux, and MSVC, Windows).

We have not determined how to use `import std` yet. To use the standard library, you can use the header syntax that is familiar to you.

## Code

This project consists of two files, being the main C++ file (`main.cpp`):
```c++
import example_module;

int main([[maybe_unused]] int argc, [[maybe_unused]] char* argv[]) {
    print("Hello, world!");

    return 0;
}
```
and the C++ module file (or effectively the "header" file of modules) (`example_module.cppm`):
```c++
module;
#include <iostream>

export module example_module;

export void print(std::string str) {
    std::cout << str << std::endl;
}
```

In the main C++ file, the only new code is the `import example_module;` line that replaces `#include <example_module.hpp>` in the old header system.
In the module file, the module starts with a `module;` statement to declare it a module, and then `export module example_module;` to set the name of the module (which is, obviously, `example_module`, and we will refer to that later), and then the addition of `export` to the function definition to mark it as something that should be visible to users of the modules. For more details on module syntax, examine the [Clang help](https://clang.llvm.org/docs/StandardCPlusPlusModules.html).

## Command Line

We will be focusing on the multi-step compilation process that improves the efficiency of build systems and Makefiles.

### Clang

We're going to use three normal commands - one to compile the module into a module interface the compiler can read, one to compile the source file with the module into an object file, and one to link the two together.

`example_module.cppm` -> `example_module.pcm`\
`main.cpp` -> `main.o`\
`main.o example_module.pcm` -> `executable`

For all commands, `-std=c++20` allows module language support. It is required on all commands except the final linker command to inform the compiler that we need to support C++ 20 language features, which modules are.

To compile the module file, the only special syntax is the `--precompile` flag in place of `-c` to tell the compiler simply to convert the module to a `.pcm`. You can use `-x c++-module` to make sure it takes the input file as a module, or trust its judgement if you're using the correct extension (like `.cppm`).

You can think about a `.pcm` file as the compiled form of a module - for precompiled headers, it would be the `.pch` and is effectively the `.o` (object) file AND the `.hpp` (header) file of this module - it defines both the declaration needed by the source file as well as the implementation needed by the linker, which severely simplifies them as a library concept as it removes the need for a header and source file to defind the same code.

`clang++ -std=c++20 --precompile example_module.cppm -o example_module.pcm`

To compile the source file, we need to tell the compiler where to load the module from with `-fmodule-file=module_name=module_path`, where _module\_name_ is the name of the module used in the `import` declaration (for us, `example_module`) and _module\_path_ is the path to the `.pcm` file we created above (`example_module.pcm`).

`clang++ -std=c++20 -fmodule-file=example_module=example_module.pcm -c main.cpp -o main.o`

Finally, to tie it all together, we simply link the object file (`main.o`) and the module file (`example_module.pcm`) together, like they were both object files.

`clang++ -std=c++20 main.o example_module.pcm -o executable`

Running `./executable` should now output `Hello, world!`.

You can test the support with these test files by running `make clang`.

### GCC

GCC's module implementation is simpler than Clang's, not requiring any special flags to define where the module comes from. We're going to use three normal commands - one to compile the module into a module interface the compiler can read, one to compile the source file with the module into an object file, and one to link the two together.

`example_module.cppm` -> `example_module.pcm`\
`main.cpp` -> `main.o`\
`main.o example_module.pcm` -> `executable`

For all commands, `-std=c++20` can be clearer about allowing module language support and forcing it. For command cleanliness, as it is not strictly necessary on GCC (since GCC uses the `-fmodules-ts` flag instead to enable modules), we will not use it, but it can only help in your projects. Note that you will have to make sure every file you build and link uses the same version of the standard, though, or GCC will error out. What is necessary for GCC that wasn't for Clang, however, is an explicit flag enabling modules - that being `-fmodules-ts`. Without this flag, it will not compile.

To compile the module file, you can use `-c` to tell the compiler simply to convert the module to a `.pcm` - it's exactly the same as compiling a normal source file, besides the different extentions (as `-fmodules-ts` should be enabled for normal source files as well, as it simply enables modules rather than making that command create a module interface). You can use `-x c++` to make sure it takes the input file as a module, or trust its judgement if you're using the correct extension (like `.cppm`).

You can think about a GCC `.pcm` file as the declarative part of a module - effectively it's header. The source is compiled into an equivalently-named `.gcm` file in the `gcm.cache` directory in the root directory from where the command is run, which is how the `main.cpp` compilation will succeed without being told where the module is.

`g++ -fmodules-ts -c example_module.cppm -o example_module.pcm`

GCC doesn't require any special flags to locate the module file, as it finds the file in the `gcm.cache` directory and uses that.

`g++ -fmodules-ts -c main.cpp -o main.o`

Finally, to tie it all together, we simply link the object file (`main.o`) and the module file (`example_module.pcm`) together, like they were both object files.

`g++ main.o example_module.pcm -o executable`

Running `./executable` should now output `Hello, world!`.

You can test the support with these test files by running `make` or `make gcc`.

### MSVC

MSVC's module implementation is, of course, very different on the surface, but it has a very similar process to Clang, albeit with the mandatory compatibility issues (MSVC doesn't support `.cppm` by default, as it uses `.ixx`, so you have to tell it to process it as a module file), but it does require you to tell the compiler where the module is, much like Clang, which has the upside of not requiring any sort of intermediary directory like `gcm.cache` is. We're going to use three normal commands - one to compile the module into a module interface the compiler can read, one to compile the source file with the module into an object file, and one to link the two together.

`example_module.cppm` -> `example_module.ifc example_module.obj`\
`main.cpp` -> `main.obj`\
`main.o example_module.ifc example_module.obj` -> `executable.exe`

For all commands, `/std:c++20` allows module language support. It is required on all commands except the final linker command to inform the compiler that we need to support C++ 20 language features, which modules are. `/EHsc` will be used to prevent warnings about the exception handler unwind semantics, but do note that it is not strictly necessary (although if you do use it in one command you must use it for all other commands for completion).

To compile the module file, you can use `/c` to tell the compiler simply to convert the module to an `.ifc` - it's exactly the same as compiling a normal source file, besides the different extentions. You can use `/interface /TP` to make sure it takes the input file as a module (`/interface` to define the moudle and `/TP` to mark it as a source file - both are required), or trust its judgement if you're using the correct extension (like `.ixx` for MSVC, although this is different from the GCC and Clang standards, which use `.cppm`).

MSVC is different in the sense that it creates two output files from the module compilation command - the `.ifc` acts as the declarator, or the `.hpp` file for the normal system, while the generated `.obj` file represents exactly that - the `.obj` file with the source code for the module that must also be linked in at the end.

`cl /EHsc /std:c++20 /c /interface /TP example_module.cppm`

To compile the source file, we need to tell the compiler where to load the module from with `/reference module_name=module_path`, where _module\_name_ is the name of the module used in the `import` declaration (for us, `example_module`) and _module\_path_ is the path to the `.ifc` file we created above (`example_module.ifc`).

`cl /EHsc /std:c++20 /c /reference example_module=example_module.ifc main.cpp /Fomain.obj`

Finally, to tie it all together, we simply link the object file (`main.obj`) and the module sources file (`example_module.obj`) together, like they were both object files, making sure to include the same `/reference` option from earlier.

`cl /EHsc /std:c++20 /reference example_module=example_module.ifc main.obj example_module.obj /Feexecutable.exe`

Running `.\executable.exe` should now output `Hello, world!`.

<!-- TODO: Fix MSVC make -->
<!-- You can test the support with these test files by running `make msvc`, if you have GNU make installed. -->