UCLASS(Abstract)
class UALSCharacterLinkedAnim : UAnimInstance {

    UPROPERTY(NotEditable, BlueprintReadOnly)
    protected UALSCharacterAnim Parent;

    UFUNCTION(BlueprintOverride)
    void BlueprintInitializeAnimation() {
        Parent = Cast<UALSCharacterAnim>(GetOwningComponent().GetAnimInstance());

#if EDITOR
        if (World.IsValid() && !World.IsGameWorld()) {
            // Use default object for editor preview.
            Parent = UALSCharacterAnim.GetDefaultObject();
        }
#endif
    }
}
