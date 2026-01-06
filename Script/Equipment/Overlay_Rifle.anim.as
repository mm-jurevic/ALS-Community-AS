UCLASS(Abstract)
class URifleOverlayAnim : UOverlayBaseAnim {

    // -------------------- Properties --------------------

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase M4A1_Relaxed_To_Ready;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase M4A1_Ready_To_Relaxed;

    // -------------------- Functions --------------------

    /* M4A1 Transition Relaxed->Ready */
    UFUNCTION()
    protected void AnimNotify_M4A1_Relaxed_To_Ready() {
        Parent.PlayTransitionChecked(Animation = M4A1_Relaxed_To_Ready, BlendInTime = 0.2, BlendOutTime = 0.2, PlayRate = 1.75, StartTime = 0.3);
    }
    /* M4A1 Transition Ready->Relaxed */
    UFUNCTION()
    protected void AnimNotify_M4A1_Ready_To_Relaxed() {
        Parent.PlayTransitionChecked(Animation = M4A1_Ready_To_Relaxed, BlendInTime = 0.2, BlendOutTime = 0.2, PlayRate = 1.5, StartTime = 0.3);
    }
}
