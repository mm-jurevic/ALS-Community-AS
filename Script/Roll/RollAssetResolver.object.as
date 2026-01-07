UCLASS(Abstract)
class URollAssetResolver {

    UPROPERTY() protected FRollAnimations RollAnimations;

    UAnimMontage GetRollAnimation(ULocomotionSystemComponent LocomotionComponent) const {
        return nullptr;
    }
}
