#ifdef USE_TRADITIONAL
#include "traditional/image_processor.h"
using Processor = ImageProcessor;
#else
#include "pimpl/image_processor_pimpl.h"
using Processor = ImageProcessorPimpl;
#endif

void user4_function()
{
    Processor proc;
    proc.processImage("test4.jpg");
}
