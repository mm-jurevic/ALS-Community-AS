class UNotifyStateMovementAction : UAnimNotifyState {

    UPROPERTY() EALSMovementAction MovementAction = EALSMovementAction::None;

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return f"MovementAction: {MovementAction :n}"; }

    UFUNCTION(BlueprintOverride)
    bool NotifyBegin(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, float TotalDuration, FAnimNotifyEventReference EventReference) const {
        if (MeshComp.GetOwner().isNotValid())
            return false;

        auto Comp = UALSMovementComponent::Get(MeshComp.GetOwner());
        if (Comp.isValid()) {
            Comp.SetMovementAction(MovementAction);
        }

        return true;
    }

    UFUNCTION(BlueprintOverride)
    bool NotifyEnd(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, FAnimNotifyEventReference EventReference) const {
        if (MeshComp.GetOwner().isNotValid())
            return false;

        auto Comp = UALSMovementComponent::Get(MeshComp.GetOwner());
        if (Comp.isValid() && Comp.MovementAction == MovementAction) {
            Comp.SetMovementAction(EALSMovementAction::None);
        }

        return true;
    }
}
