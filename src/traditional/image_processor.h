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
