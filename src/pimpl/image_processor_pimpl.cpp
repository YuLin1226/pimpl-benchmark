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
