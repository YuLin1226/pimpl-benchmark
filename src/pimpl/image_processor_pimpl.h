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
