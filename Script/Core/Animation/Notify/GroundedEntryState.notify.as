class UGroundedEntryStateNotify : UAnimNotify {

    UPROPERTY(Category = "ALS") EALSGroundedEntryState GroundedEntryState = EALSGroundedEntryState::None;

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return f"Grounded Entry State: {GroundedEntryState :n}"; }

    UFUNCTION(BlueprintOverride)
    bool Notify(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, FAnimNotifyEventReference EventReference) const {
        auto Comp = UALSMovementComponent::Get(MeshComp.GetOwner());
        if (Comp.IsValid()) {
            Comp.SetGroundedEntryState(GroundedEntryState);
        }

        return true;
    }
}
