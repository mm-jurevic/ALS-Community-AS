/*
 * Base Locomotion Character Class
 */
UCLASS(Abstract)
class ATempBaseCharacter : ACharacter {

    default bUseControllerRotationYaw = false;
    default bReplicates = true;
    default SetReplicateMovement(true);

    UPROPERTY(OverrideComponent = CharMoveComp)
    private UALSMovementComponent CharacterMovementComp;

    // TODO: private
    UPROPERTY(DefaultComponent)
    ULocomotionSystemComponent LocomotionSystemComp;

    UFUNCTION(BlueprintOverride) protected void OnStartCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { LocomotionSystemComp.OnStartCrouch(HalfHeightAdjust, ScaledHalfHeightAdjust); }
    UFUNCTION(BlueprintOverride) protected void OnEndCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { LocomotionSystemComp.OnEndCrouch(HalfHeightAdjust, ScaledHalfHeightAdjust); }
    UFUNCTION(BlueprintOverride) protected void OnJumped() { LocomotionSystemComp.OnJumped(); }
    UFUNCTION(BlueprintOverride) protected void OnMovementModeChanged(EMovementMode PrevMovementMode, EMovementMode NewMovementMode, uint8 PrevCustomMode, uint8 NewCustomMode) {
        LocomotionSystemComp.OnMovementModeChanged(NewMovementMode, PrevMovementMode, NewCustomMode, PrevCustomMode);
    }
}
