class UNotifyStateMovementAction : UAnimNotifyState {

    // ---------------- Properties ------------------------

    UPROPERTY(Category = AnimNotify)
    EALSMovementAction MovementAction = EALSMovementAction::None;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return f"MovementAction: {MovementAction :n}"; }

    UFUNCTION(BlueprintOverride)
    bool NotifyBegin(USkeletalMeshComponent meshComp, UAnimSequenceBase animation, float totalDuration, FAnimNotifyEventReference eventReference) const {
        auto baseCharacter = Cast<AALSBaseCharacter>(meshComp.GetOwner());
        if (baseCharacter.isValid()) {
            baseCharacter.SetMovementAction(MovementAction);
        }

        return true;
    }

    UFUNCTION(BlueprintOverride)
    bool NotifyEnd(USkeletalMeshComponent meshComp, UAnimSequenceBase animation, FAnimNotifyEventReference eventReference) const {
        auto baseCharacter = Cast<AALSBaseCharacter>(meshComp.GetOwner());
        if (baseCharacter.isValid() && baseCharacter.GetMovementAction() == MovementAction) {
            baseCharacter.SetMovementAction(EALSMovementAction::None);
        }

        return true;
    }
}
