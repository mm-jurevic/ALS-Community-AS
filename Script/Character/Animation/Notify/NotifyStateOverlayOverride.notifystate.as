class UNotifyStateOverlayOverride : UAnimNotifyState {

    // ---------------- Properties ------------------------

    UPROPERTY() int32 OverlayOverrideState = 0;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return f"Overlay Override State: {OverlayOverrideState}"; }

    UFUNCTION(BlueprintOverride)
    bool NotifyBegin(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, float TotalDuration, FAnimNotifyEventReference EventReference) const {
        AALSBaseCharacter Character = Cast<AALSBaseCharacter>(MeshComp.GetOwner());
        if (Character.isValid()) {
            Character.SetOverlayOverrideState(OverlayOverrideState);
        }

        return true;
    }

    UFUNCTION(BlueprintOverride)
    bool NotifyEnd(USkeletalMeshComponent MeshComp, UAnimSequenceBase Animation, FAnimNotifyEventReference EventReference) const {
        AALSBaseCharacter Character = Cast<AALSBaseCharacter>(MeshComp.GetOwner());
        if (Character.isValid()) {
            Character.SetOverlayOverrideState(0);
        }
        return true;
    }
}
