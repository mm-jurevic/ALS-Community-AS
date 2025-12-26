USTRUCT()
struct FALSDynamicMontageParams {

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "ALS|Dynamic Transition")
    UAnimSequenceBase Animation = nullptr;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "ALS|Dynamic Transition")
    float32 BlendInTime = 0.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "ALS|Dynamic Transition")
    float32 BlendOutTime = 0.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "ALS|Dynamic Transition")
    float32 PlayRate = 0.0f;

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "ALS|Dynamic Transition")
    float32 StartTime = 0.0;
};
