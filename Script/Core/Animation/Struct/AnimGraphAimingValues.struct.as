struct FALSAnimGraphAimingValues {

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Read Only Data|Anim Graph - Aiming Values")
    FRotator SmoothedAimingRotation = FRotator::ZeroRotator;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Read Only Data|Anim Graph - Aiming Values")
    FRotator SpineRotation = FRotator::ZeroRotator;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Read Only Data|Anim Graph - Aiming Values")
    FVector2D AimingAngle = FVector2D::ZeroVector;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Read Only Data|Anim Graph - Aiming Values")
    float AimSweepTime = 0.5f;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Read Only Data|Anim Graph - Aiming Values")
    float InputYawOffsetTime = 0.0f;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Read Only Data|Anim Graph - Aiming Values")
    float ForwardYawTime = 0.0f;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Read Only Data|Anim Graph - Aiming Values")
    float LeftYawTime = 0.0f;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Read Only Data|Anim Graph - Aiming Values")
    float RightYawTime = 0.0;
}
