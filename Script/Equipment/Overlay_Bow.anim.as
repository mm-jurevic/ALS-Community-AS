UCLASS(Abstract)
class UBowOverlayAnim : UOverlayBaseAnim {

    // -------------------- Properties --------------------

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Bow_Relaxed_To_Ready;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Bow_Ready_To_Relaxed;

    // -------------------- Functions --------------------

    /* Bow transition Relaxed->Ready */
    UFUNCTION()
    protected void AnimNotify_Bow_Relaxed_To_Ready() {
        Parent.PlayTransitionChecked(Animation = Bow_Relaxed_To_Ready, BlendInTime = 0.2, BlendOutTime = 0.2, PlayRate = 1.5, StartTime = 0.3);
    }
    /* Bow transition Ready->Relaxed */
    UFUNCTION()
    protected void AnimNotify_Bow_Ready_To_Relaxed() {
        Parent.PlayTransitionChecked(Animation = Bow_Ready_To_Relaxed, BlendInTime = 0.2, BlendOutTime = 0.2, PlayRate = 1.5, StartTime = 0.3);
    }
}
