UCLASS(Abstract)
class UOverlayBaseAnim : UALSCharacterLinkedAnim {
    private UOverlayComponent HeldObjectComponent;

    UFUNCTION(BlueprintOverride)
    protected void BlueprintBeginPlay() { //
        HeldObjectComponent = UOverlayComponent::Get(GetOwningActor());
    }
}
