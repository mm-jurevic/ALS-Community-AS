class UGroundedEntryStateNotify : UAnimNotify {

    // ---------------- Properties ------------------------

    UPROPERTY() EALSGroundedEntryState GroundedEntryState = EALSGroundedEntryState::None;

    // ---------------- Functions -------------------------

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return f"Grounded Entry State: {GroundedEntryState :n}"; }

    UFUNCTION(BlueprintOverride)
    bool Notify(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, FAnimNotifyEventReference EventReference) const {
        auto Character = Cast<ATempBaseCharacter>(MeshComp.GetOwner());
        if (Character.isValid()) {
            Character.SetGroundedEntryState(GroundedEntryState);
        }

        return true;
    }
}
