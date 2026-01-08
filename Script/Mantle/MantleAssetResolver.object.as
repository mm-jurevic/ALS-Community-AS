UCLASS(Abstract)
class UMantleAssetResolver {

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAsset Mantle_2m_Default;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAsset Mantle_1m_Default;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAsset Mantle_1m_LH;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAsset Mantle_1m_2H;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAsset Mantle_1m_RH;

    UPROPERTY(EditDefaultsOnly)
    protected FALSMantleAsset Mantle_1m_Box;

    FALSMantleAsset GetMantleAsset(EALSMantleType MantleType, ULocomotionSystemComponent LocomotionComponent) const {
        return FALSMantleAsset();
    }
}