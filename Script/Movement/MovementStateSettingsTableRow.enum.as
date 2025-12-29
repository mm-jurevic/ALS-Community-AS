struct FALSMovementStateSettingsTableRow {

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Movement Settings")
    FALSMovementStanceSettings VelocityDirection;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Movement Settings")
    FALSMovementStanceSettings LookingDirection;

    UPROPERTY(EditAnywhere, BlueprintReadOnly, Category = "Movement Settings")
    FALSMovementStanceSettings Aiming;
}
