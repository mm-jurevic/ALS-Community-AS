// TODO: rename
struct FALSMantleParamsAS {

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    UAnimMontage AnimMontage = nullptr;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    UCurveVector PositionCorrectionCurve = nullptr;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float StartingPosition = 0.0;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float PlayRate = 0.0;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    FVector StartingOffset = FVector::ZeroVector;
};