UCLASS(Abstract)
class UOverlayBaseAnim : UALSCharacterLinkedAnim {
    private UHeldObjectComponent HeldObjectComponent;

    UFUNCTION(BlueprintOverride)
    protected void BlueprintBeginPlay() { //
        HeldObjectComponent = UHeldObjectComponent::Get(GetOwningActor());
    }
}
