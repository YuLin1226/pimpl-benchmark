cmake_minimum_required(VERSION 3.10)
project(pimpl_benchmark)

set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Find OpenCV
find_package(OpenCV REQUIRED)
include_directories(${OpenCV_INCLUDE_DIRS})

# Traditional version
add_executable(traditional_version
    src/main.cpp
    src/traditional/image_processor.cpp
    src/users/user1.cpp
    src/users/user2.cpp
    src/users/user3.cpp
    src/users/user4.cpp
    src/users/user5.cpp
)
target_include_directories(traditional_version PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_compile_definitions(traditional_version PRIVATE USE_TRADITIONAL)
target_link_libraries(traditional_version ${OpenCV_LIBS})

# Pimpl version
add_executable(pimpl_version
    src/main.cpp
    src/pimpl/image_processor_pimpl.cpp
    src/users/user1.cpp
    src/users/user2.cpp
    src/users/user3.cpp
    src/users/user4.cpp
    src/users/user5.cpp
)
target_include_directories(pimpl_version PRIVATE ${CMAKE_SOURCE_DIR}/src)
target_compile_definitions(pimpl_version PRIVATE USE_PIMPL)
target_link_libraries(pimpl_version ${OpenCV_LIBS})

# Enable verbose build to see compilation commands
set(CMAKE_VERBOSE_MAKEFILE ON)
