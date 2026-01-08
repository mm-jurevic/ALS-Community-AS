class UNotifyStateEarlyBlendOut : UAnimNotifyState {

    UPROPERTY(Category = "ALS") UAnimMontage ThisMontage = nullptr;
    UPROPERTY(Category = "ALS") EALSMovementState MovementStateEquals = EALSMovementState::None;
    UPROPERTY(Category = "ALS") EALSStance StanceEquals = EALSStance::Standing;

    UPROPERTY(Category = "ALS") float BlendOutTime = 0.25;
    UPROPERTY(Category = "ALS") bool bCheckMovementState = false;
    UPROPERTY(Category = "ALS") bool bCheckStance = false;
    UPROPERTY(Category = "ALS") bool bCheckMovementInput = false;

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return "Early Blend Out"; }

    UFUNCTION(BlueprintOverride)
    bool NotifyTick(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, float FrameDeltaTime, FAnimNotifyEventReference EventReference) const {
        if (MeshComp.isNotValid() || MeshComp.GetAnimInstance().isNotValid())
            return false;

        UAnimInstance AnimInstance = MeshComp.GetAnimInstance();
        auto Comp = ULocomotionSystemComponent::Get(MeshComp.GetOwner());
        if (Comp.isNotValid() || AnimInstance.isNotValid())
            return false;

        bool bStopMontage = false;
        if (bCheckMovementState && Comp.GetMovementState() == MovementStateEquals) {
            bStopMontage = true;
        } else if (bCheckStance && Comp.GetStance() == StanceEquals) {
            bStopMontage = true;
        } else if (bCheckMovementInput && Comp.HasMovementInput()) {
            bStopMontage = true;
        }

        if (bStopMontage) {
            AnimInstance.Montage_Stop(BlendOutTime, ThisMontage);
        }

        return true;
    }
}
