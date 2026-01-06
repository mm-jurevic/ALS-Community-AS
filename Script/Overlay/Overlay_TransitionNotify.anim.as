UCLASS(Abstract)
class UOverlayTransitionNotifyAnim : UALSCharacterLinkedAnim {

    // -------------------- Properties --------------------

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase RelaxedToReady;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase ReadyToRelaxed;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    FOverlayTransitionParams RelaxedToReadyParams;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    FOverlayTransitionParams ReadyToRelaxedParams;

    // -------------------- Functions --------------------

    UFUNCTION()
    protected void AnimNotify_Relaxed_To_Ready() {
        Parent.PlayTransitionChecked( //
            RelaxedToReady,
            RelaxedToReadyParams.BlendInTime,
            RelaxedToReadyParams.BlendOutTime,
            RelaxedToReadyParams.PlayRate,
            RelaxedToReadyParams.StartTime);
    }
    UFUNCTION()
    protected void AnimNotify_Ready_To_Relaxed() {
        Parent.PlayTransitionChecked( //
            ReadyToRelaxed,
            ReadyToRelaxedParams.BlendInTime,
            ReadyToRelaxedParams.BlendOutTime,
            ReadyToRelaxedParams.PlayRate,
            ReadyToRelaxedParams.StartTime);
    }
}
