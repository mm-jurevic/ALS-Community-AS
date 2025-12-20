/**
 * Main class for player camera movement behavior
 */
class UALSPlayerCameraBehaviorAS : UAnimInstance {
    // ---------------- Properties ------------------------

    UPROPERTY(EditAnywhere, BlueprintReadWrite, Category = "Read Only Data|Character Information")
    bool bDebugView = false;

    // ---------------- Variables ------------------------

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSMovementState MovementState;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSMovementAction MovementAction;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    bool bLookingDirection = false;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    bool bVelocityDirection = false;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    bool bAiming = false;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSGait Gait;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSStance Stance;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    EALSViewMode ViewMode;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Read Only Data|Character Information")
    bool bRightShoulder = false;

    // ---------------- Functions ------------------------

    void SetRotationMode(EALSRotationMode rotationMode) {
        bVelocityDirection = rotationMode == EALSRotationMode::VelocityDirection;
        bLookingDirection = rotationMode == EALSRotationMode::LookingDirection;
        bAiming = rotationMode == EALSRotationMode::Aiming;
    }
}
