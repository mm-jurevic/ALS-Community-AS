UCLASS(Abstract)
class UMantleAssetResolverSample : UMantleAssetResolver {

    FALSMantleAssetAS GetMantleAsset(EALSMantleType MantleType, ULocomotionSystemComponent LocomotionComponent) const override {
        switch (MantleType) {
        case EALSMantleType::HighMantle:
        case EALSMantleType::FallingCatch:
            return Mantle_2m_Default;

        case EALSMantleType::LowMantle:
            return GetByOverlayState(LocomotionComponent.GetOverlayState());
        }
    }

    private FALSMantleAssetAS GetByOverlayState(EALSOverlayState CurrentOverlayState) const {
        switch (CurrentOverlayState) {
        case EALSOverlayState::Default:
        case EALSOverlayState::Masculine:
        case EALSOverlayState::Feminine:
            return Mantle_1m_Default;

        case EALSOverlayState::Rifle:
        case EALSOverlayState::PistolOneHanded:
        case EALSOverlayState::PistolTwoHanded:
            return Mantle_1m_RH;

        case EALSOverlayState::Injured:
        case EALSOverlayState::Bow:
        case EALSOverlayState::Torch:
        case EALSOverlayState::Binoculars:
        case EALSOverlayState::Barrel:
            return Mantle_1m_LH;

        case EALSOverlayState::HandsTied:
            return Mantle_1m_2H;

        case EALSOverlayState::Box:
            return Mantle_1m_Box;
        }
    }
}
