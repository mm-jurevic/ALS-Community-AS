class UNotifyStateMovementAction : UAnimNotifyState {

    // ---------------- Properties ------------------------

    UPROPERTY() EALSMovementAction MovementAction = EALSMovementAction::None;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return f"MovementAction: {MovementAction :n}"; }

    UFUNCTION(BlueprintOverride)
    bool NotifyBegin(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, float TotalDuration, FAnimNotifyEventReference EventReference) const {
        auto BaseCharacter = Cast<ATempBaseCharacter>(MeshComp.GetOwner());
        if (BaseCharacter.isValid()) {
            BaseCharacter.SetMovementAction(MovementAction);
        }

        return true;
    }

    UFUNCTION(BlueprintOverride)
    bool NotifyEnd(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, FAnimNotifyEventReference EventReference) const {
        auto BaseCharacter = Cast<ATempBaseCharacter>(MeshComp.GetOwner());
        if (BaseCharacter.isValid() && BaseCharacter.GetMovementAction() == MovementAction) {
            BaseCharacter.SetMovementAction(EALSMovementAction::None);
        }

        return true;
    }
}
