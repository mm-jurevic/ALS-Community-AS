class AALSCharacterAS : ATempBaseCharacter {

    // TODO use event
    protected void OnOverlayStateChanged(EALSOverlayState PreviousState) override {
        Super::OnOverlayStateChanged(PreviousState);
        ULocomotionSystemComponent::Get(this).GetHeldObjectComponent().UpdateHeldObject();
    }
}
