#pragma once

#include <QObject>
#include <QString>
#include <QUrl>
#include <QVariantMap>
#include<filesystem>
#include<memory>
#include<vector>
#include<onnxruntime_cxx_api.h>

struct RecognitionResult
{
    QString content;
    double probability = 0.0;
};

class ImageRecognizer : public QObject
{
    Q_OBJECT

public:
    // explicit ImageRecognizer(QObject *parent = nullptr);
    explicit ImageRecognizer(const std::string& modelName,const std::string& classFileName,QObject *parent = nullptr);

    RecognitionResult recognizeImage(const QUrl &imageUrl) const;

    Q_INVOKABLE QVariantMap recognize(const QUrl &imageUrl) const;
private:
    std::filesystem::path modelPath_;
    std::filesystem::path classFilePath_;
    std::string inputName_;
    std::string outputName_;

    std::vector<int64_t> inputShape_;
    int64_t inputHeight_;
    int64_t inputWidth_;


    std::vector<QString> labels_;
    Ort::Env env_;
    std::unique_ptr<Ort::Session> session_;
    Ort::MemoryInfo memoryInfo_{nullptr};
};
