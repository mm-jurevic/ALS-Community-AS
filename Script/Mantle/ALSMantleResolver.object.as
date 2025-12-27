class UALSMantleAssetResolver : UMantleAssetResolverBase {

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAssetAS Mantle_2m_Default;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAssetAS Mantle_1m_Default;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAssetAS Mantle_1m_LH;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAssetAS Mantle_1m_2H;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAssetAS Mantle_1m_RH;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAssetAS Mantle_1m_Box;

    FALSMantleAssetAS GetMantleAsset(EALSMantleType MantleType, EALSOverlayState CurrentOverlayState) override {
        switch (MantleType) {
        case EALSMantleType::HighMantle:
        case EALSMantleType::FallingCatch:
            return Mantle_2m_Default;

        case EALSMantleType::LowMantle:
            return GetByOverlayState(CurrentOverlayState);
        }
    }

    private FALSMantleAssetAS GetByOverlayState(EALSOverlayState CurrentOverlayState) {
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
