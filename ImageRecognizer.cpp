#include "ImageRecognizer.h"
#include <QCoreApplication>
#include <QFile>
#include <QTextStream>
#include <opencv2/opencv.hpp>
#include <opencv2/dnn.hpp>

namespace {
std::filesystem::path pathFromQString(const QString &path)
{
#ifdef _WIN32
    return std::filesystem::path(path.toStdWString());
#else
    const QByteArray utf8 = path.toUtf8();
    return std::filesystem::path(std::string(utf8.constData(), utf8.size()));
#endif
}

QString pathToQString(const std::filesystem::path &path)
{
#ifdef _WIN32
    return QString::fromStdWString(path.wstring());
#else
    return QString::fromUtf8(path.string());
#endif
}

std::string toUtf8String(const QString &text)
{
    const QByteArray utf8 = text.toUtf8();
    return std::string(utf8.constData(), utf8.size());
}

std::filesystem::path utf8NameToPath(const std::string &name)
{
    return pathFromQString(QString::fromUtf8(name.data(), static_cast<qsizetype>(name.size())));
}
}

ImageRecognizer::ImageRecognizer(const std::string& modelName,const std::string& classFileName,QObject *parent)
    : env_(ORT_LOGGING_LEVEL_WARNING, "TTAI-ImageRecognizer"), QObject(parent)
{

    const auto modelDir = pathFromQString(QCoreApplication::applicationDirPath()) / "models";
    modelPath_ = modelDir / utf8NameToPath(modelName);
    classFilePath_ = modelDir / utf8NameToPath(classFileName);

    Ort::SessionOptions options;
    options.SetInterOpNumThreads(6);
    options.SetGraphOptimizationLevel(GraphOptimizationLevel::ORT_ENABLE_EXTENDED);

    session_ = std::make_unique<Ort::Session>(env_, modelPath_.c_str(), options);

    Ort::AllocatorWithDefaultOptions allocator = Ort::AllocatorWithDefaultOptions();
    inputName_ = session_->GetInputNameAllocated(0, allocator).get();
    outputName_ = session_->GetOutputNameAllocated(0, allocator).get();

    inputShape_ = session_->GetInputTypeInfo(0).GetTensorTypeAndShapeInfo().GetShape();
    inputHeight_ = static_cast<int64_t>(inputShape_[2]);
    inputWidth_ = static_cast<int64_t>(inputShape_[3]);
    int64_t classNum = session_->GetOutputTypeInfo(0).GetTensorTypeAndShapeInfo().GetShape().back();

    memoryInfo_ = Ort::MemoryInfo::CreateCpu(OrtAllocatorType::OrtArenaAllocator, OrtMemType::OrtMemTypeDefault);
    QFile classFile(pathToQString(classFilePath_));
    if (!classFile.open(QIODevice::ReadOnly | QIODevice::Text))
    {
        throw std::runtime_error(
            "Failed to open class file: " + toUtf8String(pathToQString(classFilePath_)) +
            " (" + toUtf8String(classFile.errorString()) + ")");
    }

    QTextStream classStream(&classFile);
    while (!classStream.atEnd())
    {
        const QString label = classStream.readLine();
        if (!label.isEmpty())
            labels_.push_back(label);
    }

    if (labels_.size() != classNum)
    {
        throw std::runtime_error("invalid class file: " + toUtf8String(pathToQString(classFilePath_)));
    }
}
QVariantMap ImageRecognizer::recognize(const QUrl &imageUrl) const
{
    const RecognitionResult result = recognizeImage(imageUrl);

    return {
        {"content", result.content},
        {"probability", result.probability},
    };
}

RecognitionResult ImageRecognizer::recognizeImage(const QUrl &imageUrl) const
{
    const QString localPath = imageUrl.toLocalFile();
    if (localPath.isEmpty())
    {
        throw std::runtime_error("Invalid image URL: " + toUtf8String(imageUrl.toString()));
    }

    QFile imageFile(localPath);
    if (!imageFile.open(QIODevice::ReadOnly))
    {
        throw std::runtime_error(
            "Failed to open image: " + toUtf8String(localPath) +
            " (" + toUtf8String(imageFile.errorString()) + ")");
    }

    const QByteArray imageBytes = imageFile.readAll();
    const auto *begin = reinterpret_cast<const uchar *>(imageBytes.constData());
    std::vector<uchar> imageBuffer(begin, begin + imageBytes.size());
    cv::Mat img = cv::imdecode(imageBuffer, cv::IMREAD_COLOR);
    if (img.empty())
    {
        throw std::runtime_error("Failed to decode image: " + toUtf8String(localPath));
    }
    cv::cvtColor(img, img, cv::COLOR_BGR2RGB);
    cv::resize(img, img, cv::Size(inputWidth_, inputHeight_));
    img.convertTo(img, CV_32F, 1.0 / 255.0);

    std::vector<cv::Mat> channels(3);
    cv::split(img, channels);

    // 此时 imgMat 已经是 RGB，并且已经 /255.0
    channels[0] = (channels[0] - 0.485f) / 0.229f; // R
    channels[1] = (channels[1] - 0.456f) / 0.224f; // G
    channels[2] = (channels[2] - 0.406f) / 0.225f; // B

    cv::merge(channels, img);

    // NHWC->NCHW
    cv::Mat imgMat;

    cv::dnn::blobFromImage(img, imgMat);
    uint64_t inputTensorSize = 1;
    for (auto &e : inputShape_)
        inputTensorSize *= e;
    Ort::Value inputTensor = Ort::Value::CreateTensor<float>(memoryInfo_, imgMat.ptr<float>(), inputTensorSize, inputShape_.data(), inputShape_.size());

    const char *inputPtr = inputName_.data();
    const char *outputPtr = outputName_.data();
    auto outputTensor = session_->Run(Ort::RunOptions{nullptr}, &inputPtr, &inputTensor, 1, &outputPtr, 1);
    float *outputData = outputTensor.front().GetTensorMutableData<float>();

    int index = std::max_element(outputData, outputData + labels_.size()) - outputData;
    // double confidence=outputData[pred_class];

    // softmax
    std::vector<float> probs(labels_.size());
    float maxLogit = outputData[index];
    float sum = 0.0f;
    for (int i = 0; i < labels_.size(); ++i)
    {
        probs[i] = std::exp(outputData[i] - maxLogit);
        sum += probs[i];
    }
    for (auto &e : probs)
        e /= sum;

    // return std::make_pair(labels_[index], probs[index]);

    printf("Predicted class: %s, probability: %.4f\n", labels_[index].toStdString().c_str(), probs[index]);

    // Replace this function with the real model inference later.
    // return {
    //     QStringLiteral("向日葵"),
    //     0.9872,
    // };
    return {
        labels_[index],
        probs[index],
    };
}
