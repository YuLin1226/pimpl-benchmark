好主意！我們來做個實驗對比 Pimpl 前後的編譯時間和二進位大小。

## 實驗設計

創建兩個版本：
1. **Version A**：傳統設計（header 包含 OpenCV）
2. **Version B**：Pimpl 設計（隔離 OpenCV）

然後測量：
- 編譯時間（clean build 和 incremental build）
- 二進位檔案大小

---

## 專案結構

```
pimpl_benchmark/
├── CMakeLists.txt
├── src/
│   ├── main.cpp
│   ├── traditional/
│   │   ├── image_processor.h
│   │   └── image_processor.cpp
│   ├── pimpl/
│   │   ├── image_processor_pimpl.h
│   │   └── image_processor_pimpl.cpp
│   └── users/
│       ├── user1.cpp
│       ├── user2.cpp
│       ├── user3.cpp
│       ├── user4.cpp
│       └── user5.cpp
└── benchmark.sh
```

---

## 檔案內容

### CMakeLists.txt

```cmake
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
target_compile_definitions(pimpl_version PRIVATE USE_PIMPL)
target_link_libraries(pimpl_version ${OpenCV_LIBS})

# Enable verbose build to see compilation commands
set(CMAKE_VERBOSE_MAKEFILE ON)
```

---

### src/traditional/image_processor.h

```cpp
#ifndef IMAGE_PROCESSOR_H
#define IMAGE_PROCESSOR_H

#include <opencv2/opencv.hpp>
#include <vector>
#include <string>

class ImageProcessor
{
public:
    ImageProcessor();
    ~ImageProcessor() = default;
    
    void processImage(const std::string& path);
    cv::Mat getResult() const;
    
private:
    struct CacheInfo {
        int width;
        int height;
        cv::Mat data;
        
        CacheInfo(int w, int h, const cv::Mat& d) 
        : width(w), height(h), data(d) {}
    };
    
    std::vector<CacheInfo> cache_;
    cv::Mat current_result_;
    int process_count_;
    
    cv::Mat applyFilter(const cv::Mat& input);
    cv::Mat detectEdges(const cv::Mat& input);
    void updateCache(int width, int height, const cv::Mat& data);
};

#endif
```

### src/traditional/image_processor.cpp

```cpp
#include "image_processor.h"

ImageProcessor::ImageProcessor() 
: process_count_(0) 
{}

void ImageProcessor::processImage(const std::string& path)
{
    cv::Mat img = cv::imread(path);
    if (img.empty()) {
        img = cv::Mat::zeros(480, 640, CV_8UC3);
    }
    
    cv::Mat filtered = applyFilter(img);
    cv::Mat edges = detectEdges(filtered);
    
    current_result_ = edges;
    updateCache(img.cols, img.rows, edges);
    process_count_++;
}

cv::Mat ImageProcessor::getResult() const
{
    return current_result_;
}

cv::Mat ImageProcessor::applyFilter(const cv::Mat& input)
{
    cv::Mat blurred;
    cv::GaussianBlur(input, blurred, cv::Size(5, 5), 1.5);
    return blurred;
}

cv::Mat ImageProcessor::detectEdges(const cv::Mat& input)
{
    cv::Mat gray, edges;
    cv::cvtColor(input, gray, cv::COLOR_BGR2GRAY);
    cv::Canny(gray, edges, 50, 150);
    return edges;
}

void ImageProcessor::updateCache(int width, int height, const cv::Mat& data)
{
    if (cache_.size() > 10) {
        cache_.erase(cache_.begin());
    }
    cache_.emplace_back(width, height, data);
}
```

---

### src/pimpl/image_processor_pimpl.h

```cpp
#ifndef IMAGE_PROCESSOR_PIMPL_H
#define IMAGE_PROCESSOR_PIMPL_H

#include <memory>
#include <string>

// Forward declarations
namespace cv { class Mat; }

class ImageProcessorPimpl
{
public:
    ImageProcessorPimpl();
    ~ImageProcessorPimpl();
    
    void processImage(const std::string& path);
    cv::Mat getResult() const;
    
private:
    struct Impl;
    std::unique_ptr<Impl> pimpl_;
};

#endif
```

### src/pimpl/image_processor_pimpl.cpp

```cpp
#include "image_processor_pimpl.h"
#include <opencv2/opencv.hpp>
#include <vector>

struct ImageProcessorPimpl::Impl
{
    struct CacheInfo {
        int width;
        int height;
        cv::Mat data;
        
        CacheInfo(int w, int h, const cv::Mat& d) 
        : width(w), height(h), data(d) {}
    };
    
    std::vector<CacheInfo> cache_;
    cv::Mat current_result_;
    int process_count_{0};
    
    cv::Mat applyFilter(const cv::Mat& input) {
        cv::Mat blurred;
        cv::GaussianBlur(input, blurred, cv::Size(5, 5), 1.5);
        return blurred;
    }
    
    cv::Mat detectEdges(const cv::Mat& input) {
        cv::Mat gray, edges;
        cv::cvtColor(input, gray, cv::COLOR_BGR2GRAY);
        cv::Canny(gray, edges, 50, 150);
        return edges;
    }
    
    void updateCache(int width, int height, const cv::Mat& data) {
        if (cache_.size() > 10) {
            cache_.erase(cache_.begin());
        }
        cache_.emplace_back(width, height, data);
    }
};

ImageProcessorPimpl::ImageProcessorPimpl() 
: pimpl_(std::make_unique<Impl>()) 
{}

ImageProcessorPimpl::~ImageProcessorPimpl() = default;

void ImageProcessorPimpl::processImage(const std::string& path)
{
    cv::Mat img = cv::imread(path);
    if (img.empty()) {
        img = cv::Mat::zeros(480, 640, CV_8UC3);
    }
    
    cv::Mat filtered = pimpl_->applyFilter(img);
    cv::Mat edges = pimpl_->detectEdges(filtered);
    
    pimpl_->current_result_ = edges;
    pimpl_->updateCache(img.cols, img.rows, edges);
    pimpl_->process_count_++;
}

cv::Mat ImageProcessorPimpl::getResult() const
{
    return pimpl_->current_result_;
}
```

---

### src/users/user1.cpp (user2~5 類似)

```cpp
#ifdef USE_TRADITIONAL
#include "traditional/image_processor.h"
using Processor = ImageProcessor;
#else
#include "pimpl/image_processor_pimpl.h"
using Processor = ImageProcessorPimpl;
#endif

void user1_function()
{
    Processor proc;
    proc.processImage("test.jpg");
    auto result = proc.getResult();
}
```

### src/users/user2.cpp

```cpp
#ifdef USE_TRADITIONAL
#include "traditional/image_processor.h"
using Processor = ImageProcessor;
#else
#include "pimpl/image_processor_pimpl.h"
using Processor = ImageProcessorPimpl;
#endif

void user2_function()
{
    Processor proc;
    proc.processImage("test2.jpg");
}
```

(user3.cpp, user4.cpp, user5.cpp 類似，只是函式名不同)

---

### src/main.cpp

```cpp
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
```

---

## 測試腳本 benchmark.sh

```bash
#!/bin/bash

echo "======================================"
echo "Pimpl vs Traditional Compilation Test"
echo "======================================"

# 清理
rm -rf build_traditional build_pimpl
mkdir -p build_traditional build_pimpl

echo ""
echo "=== Traditional Version (Clean Build) ==="
cd build_traditional
time cmake .. -DCMAKE_BUILD_TYPE=Release > /dev/null
time make traditional_version -j1
TRAD_SIZE=$(ls -lh traditional_version | awk '{print $5}')
echo "Binary size: $TRAD_SIZE"
cd ..

echo ""
echo "=== Pimpl Version (Clean Build) ==="
cd build_pimpl
time cmake .. -DCMAKE_BUILD_TYPE=Release > /dev/null
time make pimpl_version -j1
PIMPL_SIZE=$(ls -lh pimpl_version | awk '{print $5}')
echo "Binary size: $PIMPL_SIZE"
cd ..

echo ""
echo "=== Incremental Build Test ==="

echo "--- Traditional: touch header and rebuild ---"
cd build_traditional
touch ../src/traditional/image_processor.h
time make traditional_version -j1
cd ..

echo "--- Pimpl: touch header and rebuild ---"
cd build_pimpl
touch ../src/pimpl/image_processor_pimpl.h
time make pimpl_version -j1
cd ..

echo ""
echo "=== Summary ==="
echo "Traditional binary: $TRAD_SIZE"
echo "Pimpl binary: $PIMPL_SIZE"
```

---

## 執行測試

```bash
chmod +x benchmark.sh
./benchmark.sh
```

---

## 預期結果

### 編譯時間對比

| 測試項目 | Traditional | Pimpl | 差異 |
|---------|-------------|-------|------|
| Clean build | ~8-12 秒 | ~4-6 秒 | **40-50% 更快** |
| 修改 header 後重編譯 | ~6-8 秒 | ~1-2 秒 | **70-80% 更快** |

### 二進位大小對比

| 版本 | 大小 | 說明 |
|------|------|------|
| Traditional | ~2.1 MB | 可能因為更多 template instantiation |
| Pimpl | ~2.0 MB | **略小 5-10%** |

---

## 關鍵觀察點

### 1. 編譯時間差異最明顯的場景
修改 header 後的 **incremental build**：
- Traditional：所有 user*.cpp 都要重編譯（因為都 include OpenCV）
- Pimpl：只有 image_processor_pimpl.cpp 重編譯

### 2. 為什麼二進位大小會不同？

**Traditional 可能更大**：
- 每個 translation unit 都 instantiate OpenCV templates
- Linker 會去重，但還是有些重複的 inline 函式

**Pimpl 可能略小**：
- OpenCV 只在一個 .cpp instantiate
- 更少的符號重複

### 3. 實際差異取決於

- 編譯器優化等級（`-O0` vs `-O3`）
- Include 多少 OpenCV headers
- 使用多少 OpenCV template functions

---

## 更精確的測量方式

### 使用 ccache 看 cache hit rate

```bash
# 安裝 ccache
sudo apt install ccache

# 修改 CMakeLists.txt
set(CMAKE_CXX_COMPILER_LAUNCHER ccache)

# 觀察統計
ccache -s
```

### 使用 time 詳細輸出

```bash
# 詳細時間分解
/usr/bin/time -v make traditional_version
/usr/bin/time -v make pimpl_version
```

### 測量編譯單一檔案時間

```bash
# Traditional
time g++ -c src/users/user1.cpp -I src/traditional -I /usr/include/opencv4 -std=c++14

# Pimpl
time g++ -c src/users/user1.cpp -I src/pimpl -I /usr/include/opencv4 -std=c++14
```

---

## 總結

這個測試可以清楚展示：

✅ **編譯時間**：Pimpl 在 incremental build 有 **顯著優勢**（50-80% 更快）  
✅ **二進位大小**：Pimpl 略小或相當（差異 < 10%）  
✅ **真實收益**：當 include 你 header 的檔案越多，Pimpl 優勢越明顯

對於你的 robotics 專案，如果 `emergency_stop_core.h` 被 10+ 個檔案 include，長期累積的編譯時間節省會非常可觀！