UCLASS(Abstract)
class UALSRagdollAnim : UALSCharacterLinkedAnim {

    UPROPERTY(NotEditable, BlueprintReadOnly)
    protected float FlailRate;

    private URagdollComponent RagdollComponent;

    UFUNCTION(BlueprintOverride)
    void BlueprintBeginPlay() { //
        RagdollComponent = URagdollComponent::Get(GetOwningActor());
    }

    UFUNCTION(BlueprintOverride)
    void BlueprintUpdateAnimation(float DeltaTimeX) {
        if (IsRagdolling()) {
            // Scale the Flail Rate by the velocity length. The faster the ragdoll moves, the faster the character will flail.
            const float VelocityLength = GetOwningComponent().GetPhysicsLinearVelocity(Parent.NAME__ALSCharacterAnimInstance__root).Size();
            FlailRate = Math::GetMappedRangeValueClamped(FVector2D(0.0f, 1000.0), FVector2D(0.0f, 1.0), VelocityLength);
        }
    }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected bool IsRagdolling() const { return RagdollComponent.IsValid() ? RagdollComponent.IsRagdolling() : false; }

    UFUNCTION(BlueprintPure, meta = (BlueprintThreadSafe))
    protected FPoseSnapshot GetPoseSnapshot() const { return RagdollComponent.IsValid() ? RagdollComponent.GetSavedPoseSnapshot() : FPoseSnapshot(); }
}
