#include <concepts>
#include <iostream>

int main()
{
    static_assert(std::integral<int>);
    std::cout << "Configured, built and running\n";
}
