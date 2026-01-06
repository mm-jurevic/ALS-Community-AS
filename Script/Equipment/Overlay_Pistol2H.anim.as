UCLASS(Abstract)
class UPistol2HOverlayAnim : UOverlayBaseAnim {

    // -------------------- Properties --------------------

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Pistol_2H_Relaxed_To_Ready;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Transition animation")
    UAnimSequenceBase Pistol_2H_Ready_To_Relaxed;

    // -------------------- Functions --------------------

    /* Pistol 2H Transition Relaxed->Ready */
    UFUNCTION()
    protected void AnimNotify_Pistol_2H_Relaxed_To_Ready() {
        Parent.PlayTransitionChecked(Animation = Pistol_2H_Relaxed_To_Ready, BlendInTime = 0.2, BlendOutTime = 0.2, PlayRate = 1.75, StartTime = 0.3);
    }
    /* Pistol 2H Transition Ready->Relaxed */
    UFUNCTION()
     protected void AnimNotify_Pistol_2H_Ready_To_Relaxed() {
        Parent.PlayTransitionChecked(Animation = Pistol_2H_Ready_To_Relaxed, BlendInTime = 0.2, BlendOutTime = 0.2, PlayRate = 1.5, StartTime = 0.3);
    }
}
