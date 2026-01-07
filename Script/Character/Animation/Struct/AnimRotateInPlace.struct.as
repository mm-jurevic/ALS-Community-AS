struct FALSAnimRotateInPlace {

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Rotate In Place")
    float RotateMinThreshold = -50.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Rotate In Place")
    float RotateMaxThreshold = 50.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Rotate In Place")
    float AimYawRateMinRange = 90.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Rotate In Place")
    float AimYawRateMaxRange = 270.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Rotate In Place")
    float MinPlayRate = 1.15f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Rotate In Place")
    float MaxPlayRate = 3.0;
}
