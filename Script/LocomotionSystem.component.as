class ULocomotionSystemComponent : UActorComponent {

    // -------------------- Variables --------------------

    private UALSMantleComponentAS MantleComponent;
    private UHeldObjectComponent HeldObjectComponent;
    private URagdollComponent RagdollComponent;

    // -------------------- Functions --------------------

    UFUNCTION(BlueprintOverride)
    void BeginPlay() {
        HeldObjectComponent = UHeldObjectComponent::Get(GetOwner());
        MantleComponent = UALSMantleComponentAS::Get(GetOwner());
        RagdollComponent = URagdollComponent::Get(GetOwner());

        if (MantleComponent.isValid()) {
            MantleComponent.MantleStartEvent.AddUFunction(this, n"OnMantleStart");
            MantleComponent.MantleEndEvent.AddUFunction(this, n"OnMantleEnd");
        }

        if (RagdollComponent.isValid()) {
            RagdollComponent.RagdollStartEvent.AddUFunction(this, n"OnRagdollStart");
            RagdollComponent.RagdollEndEvent.AddUFunction(this, n"OnRagdollEnd");
        }
    }

    void RagdollAction() {
        if (RagdollComponent.isValid()) {
            RagdollComponent.RagdollAction();
        }
    }

    UFUNCTION()
    private void OnRagdollStart() {
        if (HeldObjectComponent.isValid()) {
            HeldObjectComponent.ClearHeldObject();
        }

        if (MantleComponent.isValid()) {
            MantleComponent.StopMantiling();
        }
    }

    UFUNCTION()
    private void OnRagdollEnd() {
        if (HeldObjectComponent.isValid()) {
            HeldObjectComponent.UpdateHeldObject();
        }
    }

    // TODO: remove
    UHeldObjectComponent GetHeldObjectComponent() { return HeldObjectComponent; }

    UFUNCTION()
    private void OnMantleStart() { HeldObjectComponent.ClearHeldObject(); }

    UFUNCTION()
    private void OnMantleEnd() { HeldObjectComponent.UpdateHeldObject(); }
}
