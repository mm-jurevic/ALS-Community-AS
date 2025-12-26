struct FALSAnimCharacterInformation {

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    FRotator AimingRotation = FRotator::ZeroRotator;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    FRotator CharacterActorRotation = FRotator::ZeroRotator;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    FVector Velocity = FVector::ZeroVector;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    FVector RelativeVelocityDirection = FVector::ZeroVector;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    FVector Acceleration = FVector::ZeroVector;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    FVector MovementInput = FVector::ZeroVector;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    bool bIsMoving = false;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    bool bHasMovementInput = false;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    float Speed = 0.0f;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    float MovementInputAmount = 0.0f;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    float AimYawRate = 0.0f;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    float ZoomAmount = 0.0;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    EALSMovementState PrevMovementState = EALSMovementState::None;

    UPROPERTY(VisibleDefaultsOnly, BlueprintReadOnly, Category = "ALS|Character Information")
    EALSViewMode ViewMode = EALSViewMode::ThirdPerson;
};
