UCLASS(Abstract)
class URollAssetResolverSample : URollAssetResolver {

    UAnimMontage GetRollAnimation(ULocomotionSystemComponent LocomotionComponent) const override {
        switch (LocomotionComponent.GetOverlayState()) {
        case EALSOverlayState::Default:
        case EALSOverlayState::Masculine:
        case EALSOverlayState::Feminine:
            return RollAnimations.LandRoll_Default;

        case EALSOverlayState::Injured:
        case EALSOverlayState::Bow:
        case EALSOverlayState::Torch:
        case EALSOverlayState::Barrel:
            return RollAnimations.LandRoll_LH;

        case EALSOverlayState::HandsTied:
        case EALSOverlayState::Rifle:
        case EALSOverlayState::Binoculars:
        case EALSOverlayState::Box:
            return RollAnimations.LandRoll_2H;

        case EALSOverlayState::PistolOneHanded:
        case EALSOverlayState::PistolTwoHanded:
            return RollAnimations.LandRoll_RH;
        }
    }
}
