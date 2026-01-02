module;
#include <iostream>

export module example_module;

export void print(std::string str) {
    std::cout << str << std::endl;
}