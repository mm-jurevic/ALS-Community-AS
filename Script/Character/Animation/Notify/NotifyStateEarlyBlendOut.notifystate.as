class UNotifyStateEarlyBlendOut : UAnimNotifyState {

    // ---------------- Properties ------------------------

    UPROPERTY() UAnimMontage ThisMontage = nullptr;
    UPROPERTY() EALSMovementState MovementStateEquals = EALSMovementState::None;
    UPROPERTY() EALSStance StanceEquals = EALSStance::Standing;

    UPROPERTY() float BlendOutTime = 0.25;
    UPROPERTY() bool bCheckMovementState = false;
    UPROPERTY() bool bCheckStance = false;
    UPROPERTY() bool bCheckMovementInput = false;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return "Early Blend Out"; }

    UFUNCTION(BlueprintOverride)
    bool NotifyTick(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, float FrameDeltaTime, FAnimNotifyEventReference EventReference) const {
        if (MeshComp.isNotValid() || MeshComp.GetAnimInstance().isNotValid())
            return false;

        UAnimInstance AnimInstance = MeshComp.GetAnimInstance();
        ATempBaseCharacter OwnerCharacter = Cast<ATempBaseCharacter>(MeshComp.GetOwner());
        if (OwnerCharacter.isNotValid() || AnimInstance.isNotValid())
            return false;

        bool bStopMontage = false;
        if (bCheckMovementState && OwnerCharacter.GetMovementState() == MovementStateEquals) {
            bStopMontage = true;
        } else if (bCheckStance && OwnerCharacter.GetStance() == StanceEquals) {
            bStopMontage = true;
        } else if (bCheckMovementInput && OwnerCharacter.HasMovementInput()) {
            bStopMontage = true;
        }

        if (bStopMontage) {
            AnimInstance.Montage_Stop(BlendOutTime, ThisMontage);
        }

        return true;
    }
}
