UCLASS(Abstract)
class URagdollAssetResolver {

    UPROPERTY(EditDefaultsOnly)
    protected FGetUpAnimations GetUpAnimations;

    UAnimMontage GetGetUpAnimation(ULocomotionSystemComponent LocomotionComponent, bool bRagdollFaceUpState) const {
        return nullptr;
    }
}
