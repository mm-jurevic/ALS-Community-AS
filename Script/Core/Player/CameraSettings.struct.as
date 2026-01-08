struct FALSCameraSettings {

    UPROPERTY(EditAnywhere, Category = "Camera")
    float TargetArmLength = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Camera")
    FVector SocketOffset = FVector::ZeroVector;

    UPROPERTY(EditAnywhere, Category = "Camera")
    float LagSpeed = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Camera")
    float RotationLagSpeed = 0.0f;

    UPROPERTY(EditAnywhere, Category = "Camera")
    bool bDoCollisionTest = true;
}
