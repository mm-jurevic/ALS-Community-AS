struct FALSCameraGaitSettings {

    UPROPERTY(EditAnywhere, Category = "Camera")
    FALSCameraSettings Walking;

    UPROPERTY(EditAnywhere, Category = "Camera")
    FALSCameraSettings Running;

    UPROPERTY(EditAnywhere, Category = "Camera")
    FALSCameraSettings Sprinting;

    UPROPERTY(EditAnywhere, Category = "Camera")
    FALSCameraSettings Crouching;
}
