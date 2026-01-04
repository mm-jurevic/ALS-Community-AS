/*
 * Base Locomotion Character Class
 */
UCLASS(Abstract)
class ATempBaseCharacter : ACharacter {

    UPROPERTY(OverrideComponent = CharMoveComp)
    private UALSMovementComponent CharacterMovementComp;

     UPROPERTY(DefaultComponent) ULocomotionSystemComponent LocomotionSystemComp;
     default LocomotionSystemComp.CharacterMovementComp = CharacterMovementComp;

    default bUseControllerRotationYaw = false;
    default bReplicates = true;
    default SetReplicateMovement(true);

    UFUNCTION(BlueprintOverride) protected void OnMovementModeChanged(EMovementMode PrevMovementMode, EMovementMode NewMovementMode, uint8 PrevCustomMode, uint8 NewCustomMode) {
        LocomotionSystemComp.OnMovementModeChanged(NewMovementMode, PrevMovementMode, NewCustomMode, PrevCustomMode);
    }
    UFUNCTION(BlueprintOverride) protected void OnStartCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { LocomotionSystemComp.OnStartCrouch(HalfHeightAdjust, ScaledHalfHeightAdjust); }
    UFUNCTION(BlueprintOverride) protected void OnEndCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { LocomotionSystemComp.OnEndCrouch(HalfHeightAdjust, ScaledHalfHeightAdjust); }
    UFUNCTION(BlueprintOverride) protected void OnJumped() { LocomotionSystemComp.OnJumped(); }
}
