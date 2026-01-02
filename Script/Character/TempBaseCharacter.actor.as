/*
 * Base Locomotion Character Class
 */
UCLASS(Abstract)
class ATempBaseCharacter : ACharacter {

    UPROPERTY(OverrideComponent = CharMoveComp) UALSCharacterMovementComponent CharacterMovementComp;
    UPROPERTY(DefaultComponent) ULocomotionSystemComponent LocomotionSystemComp;

    default bUseControllerRotationYaw = false;
    default bReplicates = true;
    default SetReplicateMovement(true);

    // TODO use delegate
    UFUNCTION(BlueprintOverride) protected void OnMovementModeChanged(EMovementMode PrevMovementMode, EMovementMode NewMovementMode, uint8 PrevCustomMode, uint8 NewCustomMode) {
        LocomotionSystemComp.OnMovementModeChangedOld(NewMovementMode, PrevMovementMode, NewCustomMode, PrevCustomMode);
    }
    UFUNCTION(BlueprintOverride) protected void OnStartCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { LocomotionSystemComp.OnStartCrouch(HalfHeightAdjust, ScaledHalfHeightAdjust); }
    UFUNCTION(BlueprintOverride) protected void OnEndCrouch(float HalfHeightAdjust, float ScaledHalfHeightAdjust) { LocomotionSystemComp.OnEndCrouch(HalfHeightAdjust, ScaledHalfHeightAdjust); }
    UFUNCTION(BlueprintOverride) protected void OnJumped() { LocomotionSystemComp.OnJumped(); }
}
