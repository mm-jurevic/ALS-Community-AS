class ULocomotionSystemComponent : UActorComponent {

    // -------------------- Variables --------------------

    private UALSMantleComponentAS MantleComponent;
    private UHeldObjectComponent HeldObjectComponent;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        HeldObjectComponent = UHeldObjectComponent::Get(GetOwner());
        MantleComponent = UALSMantleComponentAS::Get(GetOwner());

        if (MantleComponent.isValid()) {
            MantleComponent.MantleStartEvent.AddUFunction(this, n"OnMantleStart");
            MantleComponent.MantleEndEvent.AddUFunction(this, n"OnMantleEnd");
        }
    }

    // TODO: remove
    UHeldObjectComponent GetHeldObjectComponent() { return HeldObjectComponent; }

    UFUNCTION()
    private void OnMantleStart() { HeldObjectComponent.ClearHeldObject(); }

    UFUNCTION()
    private void OnMantleEnd() { HeldObjectComponent.UpdateHeldObject(); }
}
