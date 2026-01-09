UCLASS(Abstract)
class ASampleCharacter : AALSCharacterBase {

    UPROPERTY(DefaultComponent) private UDebugComponent DebugComponent;
    UPROPERTY(DefaultComponent) private UFootstepComponent FootstepComponent;
    UPROPERTY(DefaultComponent) private UMantleComponent MantleComponent;
    UPROPERTY(DefaultComponent) private URollComponent RollComponent;
    UPROPERTY(DefaultComponent) private UOverlayComponent OverlayComponent;
    UPROPERTY(DefaultComponent) private URagdollComponent RagdollComponent;

    UFUNCTION(BlueprintOverride)
    void Possessed(AController NewController) {
        if (NewController.Class == AAIController.Get()) {
            PrintInfo("Using default AAIController — did you mean to assign a custom one?");
        }
    }
}
