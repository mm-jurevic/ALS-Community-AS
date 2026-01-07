UCLASS(Abstract)
class UMantleAssetResolver {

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

    FALSMantleAssetAS GetMantleAsset(EALSMantleType MantleType, ULocomotionSystemComponent LocomotionComponent) const {
        return FALSMantleAssetAS();
    }
}