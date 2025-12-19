UCLASS(Abstract)
class UMantleAssetResolverBase : UObject {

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

    // UFUNCTION(BlueprintEvent, BlueprintCallable, Category = "ALS|Mantle System")
    FALSMantleAssetAS GetMantleAsset(EALSMantleType mantleType, EALSOverlayState currentOverlayState) {
        return FALSMantleAssetAS();
    }
}