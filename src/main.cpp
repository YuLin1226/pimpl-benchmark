#include <iostream>

void user1_function();
void user2_function();
void user3_function();
void user4_function();
void user5_function();

int main()
{
    std::cout << "Running benchmark...\n";
    user1_function();
    user2_function();
    user3_function();
    user4_function();
    user5_function();
    std::cout << "Done.\n";
    return 0;
}
