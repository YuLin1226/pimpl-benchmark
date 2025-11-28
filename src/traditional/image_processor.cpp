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
