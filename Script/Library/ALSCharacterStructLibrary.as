// TODO: rename
struct FALSComponentAndTransformAS {

    UPROPERTY(EditAnywhere, Category = "Character Struct Library")
    FTransform Transform = FTransform::Identity;

    UPROPERTY(EditAnywhere, Category = "Character Struct Library")
    UPrimitiveComponent Component = nullptr;
};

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
    float HighPlayRate = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float HighStartPosition = 0.0;
};

// TODO: rename
struct FALSMantleParamsAS {

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    UAnimMontage AnimMontage = nullptr;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    UCurveVector PositionCorrectionCurve = nullptr;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float StartingPosition = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float PlayRate = 0.0;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    FVector StartingOffset = FVector::ZeroVector;
};

// TODO: rename
struct FALSMantleTraceSettingsAS {

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float MaxLedgeHeight = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float MinLedgeHeight = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float ReachDistance = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float ForwardTraceRadius = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Mantle System")
    float DownwardTraceRadius = 0.0;
};
