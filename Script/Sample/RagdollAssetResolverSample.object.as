UCLASS(Abstract)
class URagdollAssetResolverSample : URagdollAssetResolver {

    UAnimMontage GetGetUpAnimation(ULocomotionSystemComponent LocomotionComponent, bool bRagdollFaceUpState) const override {
        switch (LocomotionComponent.GetOverlayState()) {
        case EALSOverlayState::Default:
        case EALSOverlayState::Masculine:
        case EALSOverlayState::Feminine:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_Default : GetUpAnimations.GetUpFront_Default;

        case EALSOverlayState::Rifle:
        case EALSOverlayState::PistolOneHanded:
        case EALSOverlayState::PistolTwoHanded:
        case EALSOverlayState::Binoculars:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_RH : GetUpAnimations.GetUpFront_RH;

        case EALSOverlayState::Injured:
        case EALSOverlayState::Bow:
        case EALSOverlayState::Torch:
        case EALSOverlayState::Barrel:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_LH : GetUpAnimations.GetUpFront_LH;

        case EALSOverlayState::HandsTied:
        case EALSOverlayState::Box:
            return bRagdollFaceUpState ? GetUpAnimations.GetUpBack_2H : GetUpAnimations.GetUpFront_2H;
        }
    }
}
