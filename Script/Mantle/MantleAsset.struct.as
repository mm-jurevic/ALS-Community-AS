// TODO: rename
struct FALSMantleAssetAS {

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    UAnimMontage AnimMontage = nullptr;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    UCurveVector PositionCorrectionCurve = nullptr;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    FVector StartingOffset = FVector::ZeroVector;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float LowHeight = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float LowPlayRate = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float LowStartPosition = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float HighHeight = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float HighPlayRate = 0.0;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float HighStartPosition = 0.0;
};