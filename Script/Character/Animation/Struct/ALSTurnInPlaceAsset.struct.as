struct FALSTurnInPlaceAsset {

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Turn In Place")
    UAnimSequenceBase Animation = nullptr;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Turn In Place")
    float AnimatedAngle = 0.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Turn In Place")
    FName SlotName = NAME_None;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Turn In Place")
    float PlayRate = 1.0;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Turn In Place")
    bool ScaleTurnAngle = true;
};
