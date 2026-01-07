struct FALSAnimConfiguration {

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float AnimatedWalkSpeed = 150.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float AnimatedRunSpeed = 350.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float AnimatedSprintSpeed = 600.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float AnimatedCrouchSpeed = 150.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float VelocityBlendInterpSpeed = 12.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float GroundedLeanInterpSpeed = 4.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float InAirLeanInterpSpeed = 4.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float SmoothedAimingRotationInterpSpeed = 10.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float InputYawOffsetInterpSpeed = 8.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float TriggerPivotSpeedLimit = 200.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float FootHeight = 13.5f;

    /** Threshold value for activating dynamic transition on various animations */
    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float DynamicTransitionThreshold = 8.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float IK_TraceDistanceAboveFoot = 50.0f;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "ALS|Configuration|Main Configuration")
    float IK_TraceDistanceBelowFoot = 45.0;
}
