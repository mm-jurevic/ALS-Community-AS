class UNotifyStateOverlayOverride : UAnimNotifyState {

    // ---------------- Properties ------------------------

    UPROPERTY() int32 OverlayOverrideState = 0;

    // ---------------- Functions ------------------------

    UFUNCTION(BlueprintOverride)
    FString GetNotifyName() const { return f"Overlay Override State: {OverlayOverrideState}"; }

    UFUNCTION(BlueprintOverride)
    bool NotifyBegin(USkeletalMeshComponent meshComp, UAnimSequenceBase animation, float totalDuration, FAnimNotifyEventReference eventReference) const {
        AALSBaseCharacter Character = Cast<AALSBaseCharacter>(meshComp.GetOwner());
        if (Character.isValid()) {
            Character.SetOverlayOverrideState(OverlayOverrideState);
        }

        return true;
    }

    UFUNCTION(BlueprintOverride)
    bool NotifyEnd(USkeletalMeshComponent meshComp, UAnimSequenceBase animation, FAnimNotifyEventReference eventReference) const {
        AALSBaseCharacter Character = Cast<AALSBaseCharacter>(meshComp.GetOwner());
        if (Character.isValid()) {
            Character.SetOverlayOverrideState(0);
        }
        return true;
    }
}
