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
    bool NotifyTick(USkeletalMeshComponent meshComp, UAnimSequenceBase animation, float frameDeltaTime, FAnimNotifyEventReference eventReference) const {
        if (meshComp.isNotValid() || meshComp.GetAnimInstance().isNotValid())
            return false;

        UAnimInstance animInstance = meshComp.GetAnimInstance();
        AALSBaseCharacter ownerCharacter = Cast<AALSBaseCharacter>(meshComp.GetOwner());
        if (ownerCharacter.isNotValid() || animInstance.isNotValid())
            return false;

        bool bStopMontage = false;
        if (bCheckMovementState && ownerCharacter.GetMovementState() == MovementStateEquals) {
            bStopMontage = true;
        } else if (bCheckStance && ownerCharacter.GetStance() == StanceEquals) {
            bStopMontage = true;
        } else if (bCheckMovementInput && ownerCharacter.HasMovementInput()) {
            bStopMontage = true;
        }

        if (bStopMontage) {
            animInstance.Montage_Stop(BlendOutTime, ThisMontage);
        }

        return true;
    }
}
